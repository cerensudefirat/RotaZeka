using MediatR;

namespace RotaZeka.Application.AI.Recommend;

public sealed record AiRecommendQuery(AiRecommendRequestDto Request) : IRequest<AiRecommendResponseDto>;