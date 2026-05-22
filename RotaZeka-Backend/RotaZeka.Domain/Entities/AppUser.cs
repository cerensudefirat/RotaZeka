namespace RotaZeka.Domain.Entities;

public class AppUser
{
    public Guid Id { get; set; } = Guid.NewGuid();

    public string? FirstName { get; set; }
    public string? LastName { get; set; }

    public string Email { get; set; } = null!;

    public byte[] PasswordHash { get; set; } = null!;

    public byte[] PasswordSalt { get; set; } = null!;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ICollection<UserVisitedPlace> VisitedPlaces { get; set; }
        = new List<UserVisitedPlace>();
}