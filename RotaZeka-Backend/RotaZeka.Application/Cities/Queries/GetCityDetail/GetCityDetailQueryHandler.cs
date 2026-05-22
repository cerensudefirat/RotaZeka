using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Exceptions;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Domain.Entities;

namespace RotaZeka.Application.Cities.Queries.GetCityDetail;

public sealed class GetCityDetailQueryHandler : IRequestHandler<GetCityDetailQuery, CityDetailDto>
{
    private readonly IAppDbContext _context;
    private readonly ICurrentUserService _currentUser;

    public GetCityDetailQueryHandler(IAppDbContext context, ICurrentUserService currentUser)
    {
        _context = context;
        _currentUser = currentUser;
    }

    public async Task<CityDetailDto> Handle(GetCityDetailQuery request, CancellationToken cancellationToken)
    {
        var city = await _context.Cities
            .AsNoTracking()
            .FirstOrDefaultAsync(c => c.Id == request.CityId, cancellationToken);

        if (city is null)
            throw new NotFoundException(nameof(City), request.CityId);

        var allPlaces = await _context.Places
            .AsNoTracking()
            .Where(p => p.CityId == request.CityId)
            .OrderBy(p => p.Id)
            .Select(p => new
            {
                p.Id,
                p.Name,
                p.ShortDescription,
                p.Latitude,
                p.Longitude,
                Category = (int)p.Category,
                p.IsTop5,
                p.IsTop20
            })
            .ToListAsync(cancellationToken);

        var top5 = allPlaces
            .Where(p => p.IsTop5)
            .Select(p => new PlaceMiniDto
            {
                Id = p.Id,
                Name = p.Name,
                ShortDescription = p.ShortDescription,
                Latitude = p.Latitude,
                Longitude = p.Longitude,
                Category = p.Category
            })
            .ToList();

        var top20 = allPlaces
            .Where(p => !p.IsTop5 && p.IsTop20)
            .Select(p => new PlaceMiniDto
            {
                Id = p.Id,
                Name = p.Name,
                ShortDescription = p.ShortDescription,
                Latitude = p.Latitude,
                Longitude = p.Longitude,
                Category = p.Category
            })
            .ToList();

        var others = allPlaces
            .Where(p => !p.IsTop5 && !p.IsTop20)
            .Select(p => new PlaceMiniDto
            {
                Id = p.Id,
                Name = p.Name,
                ShortDescription = p.ShortDescription,
                Latitude = p.Latitude,
                Longitude = p.Longitude,
                Category = p.Category
            })
            .ToList();

        // ✅ Visited hesapla (token yoksa 0)
        var userId = _currentUser.UserId;
        var visitedCount = 0;

        if (userId != null)
        {
            visitedCount = await _context.UserVisitedPlaces
                .AsNoTracking()
                .CountAsync(x => x.UserId == userId && x.Place.CityId == request.CityId, cancellationToken);
        }

        var total = allPlaces.Count;
        var percent = total == 0 ? 0 : Math.Round(visitedCount * 100.0 / total, 1);

        return new CityDetailDto
        {
            Id = city.Id,
            Name = city.Name,
            PlateCode = city.PlateCode,
            TotalPlaceCount = total,
            Top5 = top5,
            Top20 = top20,
            Others = others,

            VisitedCount = visitedCount,
            VisitedPercent = percent
        };
    }
}