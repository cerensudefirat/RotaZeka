using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;
using RotaZeka.Application.Common.Interfaces;
using System.Net;
using System.Net.Http.Headers;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

namespace RotaZeka.Infrastructure.AI;

public sealed class GeminiService : IGenerativeAiService
{
    private readonly HttpClient _http;
    private readonly GeminiOptions _opt;
    private readonly IMemoryCache _cache;

    public GeminiService(HttpClient http, IOptions<GeminiOptions> opt, IMemoryCache cache)
    {
        _http = http;
        _opt = opt.Value;
        _cache = cache;
    }

    public async Task<string> GenerateJsonAsync(string prompt, object responseSchema, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(prompt))
            throw new ArgumentException("prompt boş olamaz.", nameof(prompt));

        // ✅ Cache (aynı prompt+schema için)
        var cacheKey = BuildCacheKey(prompt, responseSchema);
        if (_opt.CacheMinutes > 0 && _cache.TryGetValue(cacheKey, out string? cachedJson) && !string.IsNullOrWhiteSpace(cachedJson))
            return cachedJson!;

        // 1) İlk deneme (primary model)
        var json = await GenerateJsonWithResilienceAsync(
            model: _opt.Model,
            prompt: prompt,
            responseSchema: responseSchema,
            ct: ct,
            temperature: _opt.Temperature,
            maxOutputTokens: _opt.MaxOutputTokens,
            enableSecondPassJsonFix: true
        );

        if (_opt.CacheMinutes > 0)
            _cache.Set(cacheKey, json, TimeSpan.FromMinutes(_opt.CacheMinutes));

        return json;
    }

    private async Task<string> GenerateJsonWithResilienceAsync(
        string model,
        string prompt,
        object responseSchema,
        CancellationToken ct,
        double temperature,
        int maxOutputTokens,
        bool enableSecondPassJsonFix)
    {
        try
        {
            // ✅ 429/503 için retry + jitter
            var raw1 = await SendWithRetryAsync(
                model: model,
                prompt: prompt,
                responseSchema: responseSchema,
                ct: ct,
                temperatureOverride: temperature,
                maxOutputTokensOverride: maxOutputTokens
            );

            if (TryExtractJsonObject(raw1, out var json1))
                return json1;

            if (!enableSecondPassJsonFix)
                throw new Exception($"Gemini JSON extract failed. RAW:\n{raw1}");

            // ✅ 2) JSON “tamamlama” denemesi (daha deterministik)
            var retryPrompt = prompt +
                              "\n\nÖNEMLİ: SADECE GEÇERLİ JSON döndür. JSON'u yarım bırakma. JSON dışında hiçbir şey yazma.";
            var retryMaxTokens = Math.Max(maxOutputTokens, 2048);

            var raw2 = await SendWithRetryAsync(
                model: model,
                prompt: retryPrompt,
                responseSchema: responseSchema,
                ct: ct,
                temperatureOverride: 0.0,
                maxOutputTokensOverride: retryMaxTokens
            );

            if (TryExtractJsonObject(raw2, out var json2))
                return json2;

            throw new Exception($"Gemini JSON not found.\nRAW1:\n{raw1}\n\nRAW2:\n{raw2}");
        }
        catch (GeminiTransientException tex)
        {
            // ✅ Primary model transient fail olduysa fallback model dene
            if (!string.IsNullOrWhiteSpace(_opt.FallbackModel))
            {
                var fallback = _opt.FallbackModel!.Trim();
                if (!fallback.Equals(model, StringComparison.OrdinalIgnoreCase))
                {
                    var rawFallback = await SendWithRetryAsync(
                        model: fallback,
                        prompt: prompt,
                        responseSchema: responseSchema,
                        ct: ct,
                        temperatureOverride: temperature,
                        maxOutputTokensOverride: maxOutputTokens
                    );

                    if (TryExtractJsonObject(rawFallback, out var jsonF))
                        return jsonF;

                    // fallback’da da json çıkmazsa “2. pass” dene (opsiyonel)
                    if (enableSecondPassJsonFix)
                    {
                        var retryPrompt = prompt +
                                          "\n\nÖNEMLİ: SADECE GEÇERLİ JSON döndür. JSON'u yarım bırakma. JSON dışında hiçbir şey yazma.";
                        var retryMaxTokens = Math.Max(maxOutputTokens, 2048);

                        var rawFallback2 = await SendWithRetryAsync(
                            model: fallback,
                            prompt: retryPrompt,
                            responseSchema: responseSchema,
                            ct: ct,
                            temperatureOverride: 0.0,
                            maxOutputTokensOverride: retryMaxTokens
                        );

                        if (TryExtractJsonObject(rawFallback2, out var jsonF2))
                            return jsonF2;
                    }

                    throw new Exception($"Gemini fallback model JSON extract failed. Primary err={tex.Message}");
                }
            }

            throw; // fallback yoksa yukarı fırlat
        }
    }

    private async Task<string> SendWithRetryAsync(
        string model,
        string prompt,
        object responseSchema,
        CancellationToken ct,
        double temperatureOverride,
        int maxOutputTokensOverride)
    {
        var attempts = Math.Max(1, _opt.MaxAttempts);
        var baseDelayMs = Math.Max(50, _opt.BaseDelayMs);
        var jitterMs = Math.Max(0, _opt.JitterMs);

        for (int attempt = 1; attempt <= attempts; attempt++)
        {
            try
            {
                // DİKKAT: key’in tamamını loglama!
                if (string.IsNullOrWhiteSpace(_opt.ApiKey))
                    throw new Exception("Gemini ApiKey BOŞ geliyor. appsettings / env yanlış.");

                Console.WriteLine($"Gemini ApiKey present: {(!string.IsNullOrWhiteSpace(_opt.ApiKey))}, keyPrefix={_opt.ApiKey.Substring(0, Math.Min(6, _opt.ApiKey.Length))}");
                Console.WriteLine($"Gemini Model: {_opt.Model}");
                return await GenerateRawTextAsync(
                    model: model,
                    prompt: prompt,
                    responseSchema: responseSchema,
                    ct: ct,
                    temperatureOverride: temperatureOverride,
                    maxOutputTokensOverride: maxOutputTokensOverride
                );
            }
            catch (GeminiTransientException) when (attempt < attempts)
            {
                // exponential backoff + jitter
                var expo = Math.Pow(2, attempt - 1);
                var delay = (int)(baseDelayMs * expo);
                if (jitterMs > 0)
                    delay += Random.Shared.Next(0, jitterMs + 1);

                await Task.Delay(delay, ct);
            }
        }

        // döngüden çıkmaz; ama compiler için:
        throw new Exception("Retry loop unexpected exit.");
    }

    private async Task<string> GenerateRawTextAsync(
        string model,
        string prompt,
        object responseSchema,
        CancellationToken ct,
        double temperatureOverride,
        int maxOutputTokensOverride)
    {
        var url = $"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent";
        using var req = new HttpRequestMessage(HttpMethod.Post, url);

        req.Headers.Add("x-goog-api-key", _opt.ApiKey);
        req.Headers.Accept.Add(new MediaTypeWithQualityHeaderValue("application/json"));

        var body = new
        {
            contents = new[]
            {
                new
                {
                    role = "user",
                    parts = new[] { new { text = prompt } }
                }
            },
            generationConfig = new
            {
                responseMimeType = "application/json",
                responseSchema = responseSchema,
                maxOutputTokens = maxOutputTokensOverride,
                temperature = temperatureOverride
            }
        };

        req.Content = new StringContent(JsonSerializer.Serialize(body), Encoding.UTF8, "application/json");

        using var res = await _http.SendAsync(req, ct);
        var resBody = await res.Content.ReadAsStringAsync(ct);

        // ✅ 429 / 503 / 502 gibi transient hatalarda retry tetikle
        if (!res.IsSuccessStatusCode)
        {
            if (IsTransient(res.StatusCode, resBody))
                throw new GeminiTransientException($"Gemini transient {(int)res.StatusCode}: {Shorten(resBody, 500)}");

            throw new Exception($"Gemini error {(int)res.StatusCode}: {resBody}");
        }

        using var doc = JsonDocument.Parse(resBody);

        var text =
            doc.RootElement
               .GetProperty("candidates")[0]
               .GetProperty("content")
               .GetProperty("parts")[0]
               .GetProperty("text")
               .GetString();

        if (string.IsNullOrWhiteSpace(text))
            throw new Exception($"Gemini returned empty text. Raw: {resBody}");

        return text!;
    }

    private static bool IsTransient(HttpStatusCode code, string body)
    {
        // 429 TooManyRequests, 503 ServiceUnavailable, 502 BadGateway, 504 GatewayTimeout
        if (code is HttpStatusCode.TooManyRequests or HttpStatusCode.ServiceUnavailable or HttpStatusCode.BadGateway or HttpStatusCode.GatewayTimeout)
            return true;

        // Bazı durumlarda body’de “high demand” vb olabilir
        if (!string.IsNullOrEmpty(body) &&
            body.Contains("high demand", StringComparison.OrdinalIgnoreCase))
            return true;

        return false;
    }

    private static string Shorten(string s, int max)
    {
        if (string.IsNullOrEmpty(s)) return s;
        if (s.Length <= max) return s;
        return s.Substring(0, max) + "...";
    }

    private static string BuildCacheKey(string prompt, object responseSchema)
    {
        // prompt + schema + model/config kombinasyonunu hash’le
        var schemaJson = JsonSerializer.Serialize(responseSchema);
        var raw = $"{prompt}\n---SCHEMA---\n{schemaJson}";
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(raw));
        return "gemini:" + Convert.ToHexString(bytes);
    }

    private static bool TryExtractJsonObject(string s, out string json)
    {
        json = "";
        if (string.IsNullOrWhiteSpace(s)) return false;

        s = s.Trim();

        if (s.StartsWith("```"))
        {
            var fb = s.IndexOf('{');
            var lb = s.LastIndexOf('}');
            if (fb >= 0 && lb > fb)
            {
                json = s.Substring(fb, lb - fb + 1).Trim();
                return true;
            }
        }

        var start = s.IndexOf('{');
        var end = s.LastIndexOf('}');

        if (start < 0 || end < 0 || end <= start) return false;

        json = s.Substring(start, end - start + 1).Trim();
        return true;
    }

    private sealed class GeminiTransientException : Exception
    {
        public GeminiTransientException(string message) : base(message) { }
    }
}