using System.Text;
using System.Text.Json;
using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.AI.Recommend;

public sealed class AiRecommendQueryHandler : IRequestHandler<AiRecommendQuery, AiRecommendResponseDto>
{
    private readonly IAppDbContext _db;
    private readonly IGenerativeAiService _ai;

    // AI'nin döndürdüğü ham model (internal)
    private sealed class AiRawResponse
    {
        public string Title { get; set; } = "";
        public string Reason { get; set; } = "";
        public List<int> PlaceIds { get; set; } = new();
    }

    public AiRecommendQueryHandler(IAppDbContext db, IGenerativeAiService ai)
    {
        _db = db;
        _ai = ai;
    }

    public async Task<AiRecommendResponseDto> Handle(AiRecommendQuery query, CancellationToken ct)
    {
        var req = query.Request;

        var userText = (req.Text ?? string.Empty).Trim();
        if (string.IsNullOrWhiteSpace(userText))
            throw new Exception("AI önerisi için 'text' alanı boş olamaz.");

        var limit = Math.Clamp(req.Limit, 1, 15);

        // 1) DB’den mekanları çek (şehir seçildiyse filtrele)
        var placesQ = _db.Places.AsNoTracking();

        if (req.CityId is not null)
            placesQ = placesQ.Where(p => p.CityId == req.CityId.Value);

        // Prompt’u şişirmemek için 80 yeterli
        var places = await placesQ
            .OrderByDescending(p => p.IsTop5)
            .ThenByDescending(p => p.IsTop20)
            .Take(80)
            .Select(p => new
            {
                p.Id,
                p.Name,
                p.Category,
                p.ShortDescription
            })
            .ToListAsync(ct);

        if (places.Count == 0)
            throw new Exception("Bu şehir için mekan bulunamadı.");

        // 2) Prompt (kısa ve stabil)
        var sb = new StringBuilder();
        sb.AppendLine("Sen bir gezi rotası asistanısın.");
        sb.AppendLine("KULLANICI İSTEĞİ:");
        sb.AppendLine(userText);
        sb.AppendLine();
        sb.AppendLine("KURALLAR:");
        sb.AppendLine("- SADECE aşağıdaki listeden seçim yap. UYDURMA YAPMA.");
        sb.AppendLine("- placeIds dizisine SADECE sayı (integer) koy.");
        sb.AppendLine("- En fazla " + limit + " adet seç.");
        sb.AppendLine("- SADECE JSON döndür. Başka metin yazma.");
        sb.AppendLine();
        sb.AppendLine("LİSTE FORMAT: id | name | category | shortDescription");
        sb.AppendLine();

        foreach (var p in places)
        {
            var desc = (p.ShortDescription ?? string.Empty)
                .Replace("\n", " ")
                .Replace("\r", " ")
                .Trim();

            if (desc.Length > 120) desc = desc[..120] + "...";

            sb.AppendLine($"{p.Id} | {p.Name} | {p.Category} | {desc}");
        }

        // 3) JSON schema (AI bunu döndürecek)
        var schema = new
        {
            type = "OBJECT",
            properties = new
            {
                title = new { type = "STRING" },
                reason = new { type = "STRING" },
                placeIds = new
                {
                    type = "ARRAY",
                    items = new { type = "INTEGER" }
                }
            },
            required = new[] { "title", "reason", "placeIds" }
        };

        // 4) AI çağrısı
        var aiText = await _ai.GenerateJsonAsync(sb.ToString(), schema, ct);

        // 5) JSON ayıkla
        var jsonText = ExtractJsonObject(aiText);

        // 6) Parse (ham response)
        AiRawResponse? parsedRaw;
        try
        {
            parsedRaw = JsonSerializer.Deserialize<AiRawResponse>(
                jsonText,
                new JsonSerializerOptions { PropertyNameCaseInsensitive = true }
            );
        }
        catch (JsonException ex)
        {
            throw new Exception($"AI JSON parse failed. Raw JSON: {jsonText}", ex);
        }

        if (parsedRaw is null || parsedRaw.PlaceIds.Count == 0)
            throw new Exception($"AI çıktı boş/eksik. Raw JSON: {jsonText}");

        // 7) Güvenlik: sadece listede olan id'ler + limit
        var allowed = places.Select(x => x.Id).ToHashSet();

        var chosenIds = parsedRaw.PlaceIds
            .Where(id => allowed.Contains(id))
            .Distinct()
            .Take(limit)
            .ToList();

        if (chosenIds.Count == 0)
            throw new Exception($"AI önerisi listeden geçerli id seçemedi. Raw JSON: {jsonText}");

        // 8) DB’den tek sorgu ile özet çek
        var chosenPlaces = await _db.Places.AsNoTracking()
            .Where(p => chosenIds.Contains(p.Id))
            .Select(p => new PlaceSummaryDto
            {
                Id = p.Id,
                Name = p.Name,
                Category = p.Category.ToString(),
                ShortDescription = p.ShortDescription,
                Latitude = p.Latitude,
                Longitude = p.Longitude
            })
            .ToListAsync(ct);

        // AI sırasını korumak için chosenIds sırasına göre sırala
        var map = chosenPlaces.ToDictionary(x => x.Id, x => x);
        var ordered = chosenIds.Where(map.ContainsKey).Select(id => map[id]).ToList();

        // 9) Response (artık places[] dönüyoruz)
        return new AiRecommendResponseDto
        {
            Title = string.IsNullOrWhiteSpace(parsedRaw.Title) ? "Önerilen Rota" : parsedRaw.Title,
            Reason = string.IsNullOrWhiteSpace(parsedRaw.Reason) ? "İsteğine uygun yerler seçildi." : parsedRaw.Reason,
            Places = ordered
        };
    }

    private static string ExtractJsonObject(string s)
    {
        if (string.IsNullOrWhiteSpace(s))
            throw new Exception("AI boş çıktı döndürdü.");

        s = s.Trim();

        // ```json ... ``` varsa içini al
        if (s.StartsWith("```"))
        {
            var firstBrace = s.IndexOf('{');
            var lastBrace = s.LastIndexOf('}');
            if (firstBrace >= 0 && lastBrace > firstBrace)
                return s.Substring(firstBrace, lastBrace - firstBrace + 1).Trim();
        }

        var start = s.IndexOf('{');
        var end = s.LastIndexOf('}');

        if (start < 0 || end < 0 || end <= start)
            throw new Exception($"AI JSON bulunamadı. Raw: {s}");

        return s.Substring(start, end - start + 1).Trim();
    }
}