using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.Users.Me;

public sealed class UpdateMeCommandHandler : IRequestHandler<UpdateMeCommand>
{
    private readonly IAppDbContext _db;
    private readonly ICurrentUserService _current;

    public UpdateMeCommandHandler(IAppDbContext db, ICurrentUserService current)
    {
        _db = db;
        _current = current;
    }

    public async Task Handle(UpdateMeCommand request, CancellationToken ct)
    {
        var userId = _current.UserId;

        var user = await _db.Users
            .FirstOrDefaultAsync(u => u.Id == userId, ct);

        if (user is null)
            throw new UnauthorizedAccessException("User not found.");

        // basit validasyon
        if (request.Request.FirstName?.Length > 50) throw new ArgumentException("FirstName too long");
        if (request.Request.LastName?.Length > 50) throw new ArgumentException("LastName too long");

        user.FirstName = request.Request.FirstName?.Trim();
        user.LastName = request.Request.LastName?.Trim();

        await _db.SaveChangesAsync(ct);
    }
}