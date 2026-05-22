namespace RotaZeka.Infrastructure.AI;

public sealed class GeminiOptions
{
    public string ApiKey { get; set; } = "";
    public string Model { get; set; } = "gemini-flash-latest";
    public double Temperature { get; set; } = 0.2;
    public int MaxOutputTokens { get; set; } = 1024;

    // ✅ Gün 7 ekleri
    public string? FallbackModel { get; set; } = null; // örn: "gemini-1.5-flash"
    public int MaxAttempts { get; set; } = 3;          // toplam deneme (1 + retry)
    public int BaseDelayMs { get; set; } = 250;        // 250, 500, 1000...
    public int JitterMs { get; set; } = 250;           // rastgele ek gecikme
    public int CacheMinutes { get; set; } = 3;         // aynı istekleri cache’le
}