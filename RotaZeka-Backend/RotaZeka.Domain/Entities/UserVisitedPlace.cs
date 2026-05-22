namespace RotaZeka.Domain.Entities;

public class UserVisitedPlace
{
    public Guid UserId { get; set; }
    public AppUser User { get; set; } = null!;

    public int PlaceId { get; set; }
    public Place Place { get; set; } = null!;

    public DateTime VisitedAt { get; set; } = DateTime.UtcNow;
}