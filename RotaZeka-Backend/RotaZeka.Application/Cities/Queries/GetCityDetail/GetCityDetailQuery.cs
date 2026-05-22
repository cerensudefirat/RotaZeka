using MediatR;

namespace RotaZeka.Application.Cities.Queries.GetCityDetail;

public sealed record GetCityDetailQuery(int CityId) : IRequest<CityDetailDto>;