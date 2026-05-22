namespace RotaZeka.Application.Users.Me;

public sealed record VisitedCityDto(
    int CityId,
    string CityName,
    int VisitedPlaceCount
);

public sealed record MeResponse(
    string Email,
    string? FirstName,
    string? LastName,
    IReadOnlyList<VisitedCityDto> VisitedCities
);

public sealed record UpdateMeRequest(
    string? FirstName,
    string? LastName
);