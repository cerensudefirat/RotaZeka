using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.Auth.Login;

public class LoginQueryHandler : IRequestHandler<LoginQuery, AuthResponseDto>
{
    private readonly IAppDbContext _db;
    private readonly IPasswordHasher _hasher;
    private readonly IJwtTokenGenerator _jwt;
    private readonly ILogger<LoginQueryHandler> _logger;

    public LoginQueryHandler(
        IAppDbContext db,
        IPasswordHasher hasher,
        IJwtTokenGenerator jwt,
        ILogger<LoginQueryHandler> logger)
    {
        _db = db;
        _hasher = hasher;
        _jwt = jwt;
        _logger = logger;
    }

    public async Task<AuthResponseDto> Handle(LoginQuery request, CancellationToken ct)
    {
        var email = (request.Email ?? string.Empty).Trim().ToLowerInvariant();
        var password = (request.Password ?? string.Empty).Trim();

        _logger.LogInformation("Login attempt. email(normalized)={Email}, passwordLen={Len}", email, password.Length);

        var user = await _db.Users.FirstOrDefaultAsync(x => x.Email == email, ct);
        if (user is null)
        {
            _logger.LogInformation("Login failed: user not found for email={Email}", email);
            throw new Exception("E-posta veya şifre hatalı.");
        }

        var ok = _hasher.Verify(password, user.PasswordHash, user.PasswordSalt);
        _logger.LogInformation("Password verify result={Ok} for email={Email}", ok, email);

        if (!ok) throw new Exception("E-posta veya şifre hatalı.");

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