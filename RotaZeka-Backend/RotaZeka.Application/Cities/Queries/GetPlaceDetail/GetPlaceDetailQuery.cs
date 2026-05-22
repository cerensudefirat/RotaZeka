using MediatR;

namespace RotaZeka.Application.Places.Queries.GetPlaceDetail;

public sealed record GetPlaceDetailQuery(int PlaceId) : IRequest<PlaceDetailDto>;