using MediatR;

namespace RotaZeka.Application.AI.RecommendNearby
{
    public class AiRecommendNearbyQuery : IRequest<AiRecommendNearbyResponseDto>
    {
        public AiRecommendNearbyRequestDto Request { get; }

        public AiRecommendNearbyQuery(AiRecommendNearbyRequestDto request)
        {
            Request = request;
        }
    }
}