using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Domain.Entities;

namespace RotaZeka.Application.Visited.MarkVisited;

public class MarkVisitedCommandHandler : IRequestHandler<MarkVisitedCommand, string>
{
    private readonly IAppDbContext _db;
    private readonly ICurrentUserService _current;

    public MarkVisitedCommandHandler(IAppDbContext db, ICurrentUserService current)
    {
        _db = db;
        _current = current;
    }

    public async Task<string> Handle(MarkVisitedCommand request, CancellationToken ct)
    {
        var userId = _current.UserId;
        if (userId is null) throw new Exception("Unauthorized");

        // Place var mı?
        var placeExists = await _db.Places.AnyAsync(p => p.Id == request.PlaceId, ct);
        if (!placeExists) throw new Exception("Place not found");

        // Zaten visited mı?
        var already = await _db.UserVisitedPlaces
            .AnyAsync(x => x.UserId == userId && x.PlaceId == request.PlaceId, ct);

        if (already) return "Already visited";

        _db.UserVisitedPlaces.Add(new UserVisitedPlace
        {
            UserId = userId.Value,
            PlaceId = request.PlaceId,
            VisitedAt = DateTime.UtcNow
        });

        await _db.SaveChangesAsync(ct);

        return "Visited saved";
    }
}