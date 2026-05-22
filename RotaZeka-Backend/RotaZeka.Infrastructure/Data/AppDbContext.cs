using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Interfaces;
using RotaZeka.Domain.Entities;

namespace RotaZeka.Infrastructure.Data
{
    public class AppDbContext : DbContext, IAppDbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options)
            : base(options)
        {
        }

        public DbSet<City> Cities => Set<City>();
        public DbSet<Place> Places => Set<Place>();

        public DbSet<AppUser> Users => Set<AppUser>();
        public DbSet<UserVisitedPlace> UserVisitedPlaces => Set<UserVisitedPlace>();

        public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
            => base.SaveChangesAsync(cancellationToken);

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // ✅ City - Place : TEK ilişki (City.Places <-> Place.City)
            modelBuilder.Entity<City>(b =>
            {
                b.HasMany(c => c.Places)
                    .WithOne(p => p.City)
                    .HasForeignKey(p => p.CityId)
                    .IsRequired()
                    .OnDelete(DeleteBehavior.Restrict);
            });

            // ✅ UserVisitedPlace join table: composite key + FK'ler
            modelBuilder.Entity<UserVisitedPlace>(b =>
            {
                b.HasKey(x => new { x.UserId, x.PlaceId });

                b.HasOne(x => x.User)
                    .WithMany()
                    .HasForeignKey(x => x.UserId)
                    .IsRequired()
                    .OnDelete(DeleteBehavior.Cascade);

                b.HasOne(x => x.Place)
                    .WithMany()
                    .HasForeignKey(x => x.PlaceId)
                    .IsRequired()
                    .OnDelete(DeleteBehavior.Cascade);
            });
        }
    }
}