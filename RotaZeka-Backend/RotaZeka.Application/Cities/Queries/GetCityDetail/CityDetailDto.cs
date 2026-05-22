using RotaZeka.Application.Cities.Queries.GetCityDetail;

public sealed class CityDetailDto
{
    public int Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public string PlateCode { get; init; } = string.Empty;

    public int TotalPlaceCount { get; init; }

    public int VisitedCount { get; set; }
    public double VisitedPercent { get; set; }

    public List<PlaceMiniDto> Top5 { get; init; } = new();
    public List<PlaceMiniDto> Top20 { get; init; } = new();
    public List<PlaceMiniDto> Others { get; init; } = new();
}