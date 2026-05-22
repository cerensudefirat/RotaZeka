namespace RotaZeka.Application.Cities.Queries.GetCityDetail;

public sealed class PlaceMiniDto
{
    public int Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string ShortDescription { get; init; } = string.Empty;

    public double Latitude { get; init; }
    public double Longitude { get; init; }

    public int Category { get; init; } // enum'u int döndürmek Flutter için kolay
}