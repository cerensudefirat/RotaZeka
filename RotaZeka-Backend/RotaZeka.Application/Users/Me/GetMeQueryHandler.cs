using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.Users.Me;

public sealed class GetMeQueryHandler : IRequestHandler<GetMeQuery, MeResponse>
{
    private readonly IAppDbContext _db;
    private readonly ICurrentUserService _current;

    public GetMeQueryHandler(IAppDbContext db, ICurrentUserService current)
    {
        _db = db;
        _current = current;
    }

    public async Task<MeResponse> Handle(GetMeQuery request, CancellationToken ct)
    {
        var userId = _current.UserId;

        if (userId is null)
            throw new UnauthorizedAccessException("User is not authenticated.");

        Console.WriteLine($"👤 GET ME CURRENT USER ID: {userId.Value}");

        var user = await _db.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.Id == userId.Value, ct);

        if (user is null)
            throw new UnauthorizedAccessException("User not found.");

        Console.WriteLine($"👤 GET ME USER EMAIL: {user.Email}");

        var rawVisitedCount = await _db.UserVisitedPlaces
            .AsNoTracking()
            .CountAsync(x => x.UserId == userId.Value, ct);

        Console.WriteLine($"👤 RAW VISITED COUNT FOR USER: {rawVisitedCount}");

        var rows = await (
            from visited in _db.UserVisitedPlaces.AsNoTracking()
            join place in _db.Places.AsNoTracking()
                on visited.PlaceId equals place.Id
            join city in _db.Cities.AsNoTracking()
                on place.CityId equals city.Id
            where visited.UserId == userId.Value
            select new
            {
                UserId = visited.UserId,
                PlaceId = place.Id,
                PlaceName = place.Name,
                CityId = city.Id,
                CityName = city.Name
            }
        ).ToListAsync(ct);

        Console.WriteLine($"👤 JOINED VISITED ROW COUNT: {rows.Count}");

        foreach (var row in rows)
        {
            Console.WriteLine(
                $"👤 VISITED ROW => UserId={row.UserId}, PlaceId={row.PlaceId}, PlaceName={row.PlaceName}, CityId={row.CityId}, CityName={row.CityName}"
            );
        }

        var visitedCities = rows
            .GroupBy(x => new
            {
                x.CityId,
                x.CityName
            })
            .Select(g => new VisitedCityDto(
                CityId: g.Key.CityId,
                CityName: g.Key.CityName,
                VisitedPlaceCount: g
                    .Select(x => x.PlaceId)
                    .Distinct()
                    .Count()
            ))
            .OrderByDescending(x => x.VisitedPlaceCount)
            .ThenBy(x => x.CityName)
            .ToList();

        Console.WriteLine($"👤 VISITED CITIES COUNT: {visitedCities.Count}");

        return new MeResponse(
            Email: user.Email ?? "",
            FirstName: user.FirstName,
            LastName: user.LastName,
            VisitedCities: visitedCities
        );
    }
}