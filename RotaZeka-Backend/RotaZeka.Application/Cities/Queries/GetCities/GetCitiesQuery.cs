using MediatR;

namespace RotaZeka.Application.Cities.Queries.GetCities
{
    public record GetCitiesQuery : IRequest<List<CityDto>>;

    public record CityDto(int Id, string Name, string PlateCode);
}