using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.Cities.Queries.GetCities
{
    public class GetCitiesQueryHandler : IRequestHandler<GetCitiesQuery, List<CityDto>>
    {
        private readonly IAppDbContext _context;

        public GetCitiesQueryHandler(IAppDbContext context)
        {
            _context = context;
        }

        public async Task<List<CityDto>> Handle(GetCitiesQuery request, CancellationToken cancellationToken)
        {
            return await _context.Cities
                .AsNoTracking()
                .OrderBy(c => c.Id)
                .Select(c => new CityDto(c.Id, c.Name, c.PlateCode))
                .ToListAsync(cancellationToken);
        }
    }
}