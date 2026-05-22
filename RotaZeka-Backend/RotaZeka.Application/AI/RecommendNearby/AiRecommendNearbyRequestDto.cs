namespace RotaZeka.Application.AI.RecommendNearby
{
    public class AiRecommendNearbyRequestDto
    {
        public int OriginCityId { get; set; }
        public string Text { get; set; } = string.Empty;

        // Kaç şehir adayı arasından seçeceğiz
        public int CandidateCount { get; set; } = 5;

        // Max mesafe (km) - opsiyonel
        public int MaxDistanceKm { get; set; } = 350;
    }
}