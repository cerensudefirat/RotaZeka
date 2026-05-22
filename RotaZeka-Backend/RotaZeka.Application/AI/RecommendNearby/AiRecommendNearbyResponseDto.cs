using RotaZeka.Application.AI.Recommend;

namespace RotaZeka.Application.AI.RecommendNearby
{
    public class AiRecommendNearbyResponseDto
    {
        public NearbyCityDto DestinationCity { get; set; } = null!;
        public string Reason { get; set; } = string.Empty;
        public AiRecommendResponseDto Recommend { get; set; } = null!;
    }

    public class NearbyCityDto
    {
        public int Id { get; set; }
        public string Name { get; set; } = string.Empty;
        public double DistanceKm { get; set; }
    }
}