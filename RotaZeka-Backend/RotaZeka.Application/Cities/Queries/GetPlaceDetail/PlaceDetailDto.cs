namespace RotaZeka.Application.Places.Queries.GetPlaceDetail;

public sealed class PlaceDetailDto
{
    public int Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string ShortDescription { get; init; } = string.Empty;

    public double Latitude { get; init; }
    public double Longitude { get; init; }

    public int Category { get; init; }

    public CityMiniDto City { get; init; } = new();

    public sealed class CityMiniDto
    {
        public int Id { get; init; }
        public string Name { get; init; } = string.Empty;
    }
}