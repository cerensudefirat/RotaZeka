using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Domain.Entities;

namespace RotaZeka.Application.Auth.Register;

public class RegisterCommandHandler : IRequestHandler<RegisterCommand, AuthResponseDto>
{
    private readonly IAppDbContext _db;
    private readonly IPasswordHasher _hasher;
    private readonly IJwtTokenGenerator _jwt;

    public RegisterCommandHandler(IAppDbContext db, IPasswordHasher hasher, IJwtTokenGenerator jwt)
    {
        _db = db;
        _hasher = hasher;
        _jwt = jwt;
    }

    public async Task<AuthResponseDto> Handle(RegisterCommand request, CancellationToken ct)
    {
        var email = request.Email.Trim().ToLowerInvariant();

        // Basit validasyon
        var firstName = (request.FirstName ?? "").Trim();
        var lastName = (request.LastName ?? "").Trim();

        if (string.IsNullOrWhiteSpace(firstName))
            throw new Exception("Ad boş olamaz.");
        if (string.IsNullOrWhiteSpace(lastName))
            throw new Exception("Soyad boş olamaz.");
        if (firstName.Length > 50)
            throw new Exception("Ad en fazla 50 karakter olabilir.");
        if (lastName.Length > 50)
            throw new Exception("Soyad en fazla 50 karakter olabilir.");

        var exists = await _db.Users.AnyAsync(x => x.Email == email, ct);
        if (exists) throw new Exception("Bu e-posta zaten kayıtlı.");

        var (hash, salt) = _hasher.CreateHash(request.Password);

        var user = new AppUser
        {
            Email = email,
            PasswordHash = hash,
            PasswordSalt = salt,
            CreatedAt = DateTime.UtcNow,

            FirstName = firstName,
            LastName = lastName
        };

        _db.Users.Add(user);
        await _db.SaveChangesAsync(ct);

        var (token, expiresAt) = _jwt.Generate(user);

        return new AuthResponseDto
        {
            UserId = user.Id,
            Email = user.Email,
            Token = token,
            ExpiresAtUtc = expiresAt
        };
    }
}