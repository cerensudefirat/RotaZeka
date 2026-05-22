namespace RotaZeka.Application.AI.Recommend;

public sealed class PlaceSummaryDto
{
    public int Id { get; set; }
    public string Name { get; set; } = "";

    public string? Category { get; set; }
    public string? ShortDescription { get; set; }

    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
}