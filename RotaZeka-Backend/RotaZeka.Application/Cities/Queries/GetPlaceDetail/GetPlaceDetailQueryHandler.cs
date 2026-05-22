using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.Common.Exceptions;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.Places.Queries.GetPlaceDetail;

public sealed class GetPlaceDetailQueryHandler : IRequestHandler<GetPlaceDetailQuery, PlaceDetailDto>
{
    private readonly IAppDbContext _context;

    public GetPlaceDetailQueryHandler(IAppDbContext context)
    {
        _context = context;
    }

    public async Task<PlaceDetailDto> Handle(GetPlaceDetailQuery request, CancellationToken cancellationToken)
    {
        var place = await _context.Places
            .AsNoTracking()
            .Where(p => p.Id == request.PlaceId)
            .Select(p => new
            {
                p.Id,
                p.Name,
                p.ShortDescription,
                p.Latitude,
                p.Longitude,
                Category = (int)p.Category,
                CityId = p.City.Id,
                CityName = p.City.Name
            })
            .FirstOrDefaultAsync(cancellationToken);

        if (place is null)
            throw new NotFoundException("Place", request.PlaceId);

        return new PlaceDetailDto
        {
            Id = place.Id,
            Name = place.Name,
            ShortDescription = place.ShortDescription,
            Latitude = place.Latitude,
            Longitude = place.Longitude,
            Category = place.Category,
            City = new PlaceDetailDto.CityMiniDto
            {
                Id = place.CityId,
                Name = place.CityName
            }
        };
    }
}