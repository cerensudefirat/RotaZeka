using Microsoft.Extensions.DependencyInjection;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Infrastructure.Security;

namespace RotaZeka.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services)
    {
        services.AddScoped<IPasswordHasher, PasswordHasher>();
        services.AddScoped<IJwtTokenGenerator, JwtTokenGenerator>();

        return services;
    }
}