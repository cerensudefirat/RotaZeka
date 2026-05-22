using RotaZeka.Domain.Entities;

namespace RotaZeka.Application.Common.Interfaces;

public interface IJwtTokenGenerator
{
    (string Token, DateTime ExpiresAtUtc) Generate(AppUser user);
}