using MediatR;
using Microsoft.EntityFrameworkCore;
using RotaZeka.Application.AI.Recommend;
using RotaZeka.Application.Common;
using RotaZeka.Application.Common.Interfaces;

namespace RotaZeka.Application.AI.RecommendNearby;

public class AiRecommendNearbyQueryHandler
    : IRequestHandler<AiRecommendNearbyQuery, AiRecommendNearbyResponseDto>
{
    private readonly IAppDbContext _db;
    private readonly IGenerativeAiService _ai;
    private readonly IMediator _mediator;

    public AiRecommendNearbyQueryHandler(IAppDbContext db, IGenerativeAiService ai, IMediator mediator)
    {
        _db = db;
        _ai = ai;
        _mediator = mediator;
    }

    private class CityCentroid
    {
        public int CityId { get; set; }
        public string CityName { get; set; } = string.Empty;
        public double Lat { get; set; }
        public double Lng { get; set; }
    }

    private class AiCityPick
    {
        public int destinationCityId { get; set; }
        public string reason { get; set; } = string.Empty;
    }

    public async Task<AiRecommendNearbyResponseDto> Handle(AiRecommendNearbyQuery query, CancellationToken ct)
    {

        var req = query.Request;
        var userText = (req.Text ?? "").Trim();
        if (string.IsNullOrWhiteSpace(userText))
            throw new Exception("Yakın öneri için 'prompt' boş olamaz.");

        if (req.OriginCityId <= 0)
            throw new ArgumentException("OriginCityId geçersiz.");


        // 1) City centroid’lerini Place’lerden çıkar (DB’de City lat/lng yok)
        var centroids = await _db.Places
            .AsNoTracking()
            .GroupBy(p => new { p.CityId, p.City.Name })
            .Select(g => new CityCentroid
            {
                CityId = g.Key.CityId,
                CityName = g.Key.Name,
                Lat = g.Average(x => x.Latitude),
                Lng = g.Average(x => x.Longitude),
            })
            .ToListAsync(ct);

        var origin = centroids.FirstOrDefault(x => x.CityId == req.OriginCityId);
        if (origin == null)
            throw new Exception("Bu şehir için koordinat çıkarılamadı (place verisi yok olabilir).");

        // 2) Yakın şehir adayları
        var candidates = centroids
            .Where(x => x.CityId != req.OriginCityId)
            .Select(x => new NearbyCityDto
            {
                Id = x.CityId,
                Name = x.CityName,
                DistanceKm = GeoDistance.HaversineKm(origin.Lat, origin.Lng, x.Lat, x.Lng)
            })
            .Where(x => x.DistanceKm <= req.MaxDistanceKm)
            .OrderBy(x => x.DistanceKm)
            .Take(Math.Max(1, req.CandidateCount))
            .ToList();

        if (candidates.Count == 0)
            throw new Exception("Yakında şehir bulunamadı. MaxDistanceKm artırılabilir.");

        // 3) Gemini: adaylar arasından 1 şehir seçsin + gerekçe dönsün (JSON)
        var candidatesForPrompt = candidates
            .Select(c => new { id = c.Id, name = c.Name, distanceKm = Math.Round(c.DistanceKm, 1) })
            .ToList();

        var pickPrompt = $"""
Kullanıcı şu şehirde: {origin.CityName}
Kullanıcının isteği: "{req.Text}"

Aşağıda kullanıcının şehri dışında yakın şehir adayları var:
{System.Text.Json.JsonSerializer.Serialize(candidatesForPrompt)}

Görev:
- Bu adaylar içinden EN UYGUN 1 şehir seç.
- "destinationCityId" alanı seçtiğin şehrin id'si olsun.
- "reason" alanı Türkçe 1-2 cümle kısa gerekçe olsun.
- SADECE JSON döndür. Ek metin ekleme.
""";

        var responseSchema = new
        {
            type = "OBJECT",
            properties = new
            {
                destinationCityId = new { type = "INTEGER" },
                reason = new { type = "STRING" }
            },
            required = new[] { "destinationCityId", "reason" }
        };

        var pickJson = await _ai.GenerateJsonAsync(pickPrompt, responseSchema, ct);

        AiCityPick pick;
        try
        {
            pick = System.Text.Json.JsonSerializer.Deserialize<AiCityPick>(
                pickJson,
                new System.Text.Json.JsonSerializerOptions { PropertyNameCaseInsensitive = true }
            ) ?? throw new Exception("AI JSON boş döndü.");
        }
        catch
        {
            // AI parse edilemezse MVP fallback: en yakın şehir
            pick = new AiCityPick
            {
                destinationCityId = candidates.First().Id,
                reason = "En yakın şehir olduğu için önerildi."
            };
        }

        var selected = candidates.FirstOrDefault(x => x.Id == pick.destinationCityId)
                       ?? candidates.First(); // güvenli fallback

        var reason = string.IsNullOrWhiteSpace(pick.reason)
            ? $"Yakın olduğu için önerildi: {selected.Name} (~{selected.DistanceKm:0} km)."
            : pick.reason.Trim();

        // 4) Seçilen şehir için mevcut AiRecommend’i reuse et
        var recommend = await _mediator.Send(
            new AiRecommendQuery(new AiRecommendRequestDto
            {
                CityId = selected.Id,
                Text = req.Text
            }),
            ct
        );

        return new AiRecommendNearbyResponseDto
        {
            DestinationCity = selected,
            Reason = reason,
            Recommend = recommend
        };
    }
}