using Microsoft.EntityFrameworkCore;
using RotaZeka.Domain.Entities;

namespace RotaZeka.Application.Common.Interfaces;

public interface IAppDbContext
{
    DbSet<City> Cities { get; }
    DbSet<Place> Places { get; }

    DbSet<AppUser> Users { get; }
    DbSet<UserVisitedPlace> UserVisitedPlaces { get; }

    Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
}