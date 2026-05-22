namespace RotaZeka.Application.AI.Recommend;

public sealed class AiRecommendResponseDto
{
    public string Title { get; set; } = "";
    public string Reason { get; set; } = "";

    // ✅ Artık ID değil, doğrudan özet listesi dönüyoruz
    public List<PlaceSummaryDto> Places { get; set; } = new();
}