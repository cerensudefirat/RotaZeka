using MediatR;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.AI.Recommend;
using RotaZeka.Application.AI.RecommendNearby;

namespace RotaZeka.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class AiController : ControllerBase
{
    private readonly IMediator _mediator;

    public AiController(IMediator mediator)
    {
        _mediator = mediator;
    }

    [HttpPost("recommend")]
    public async Task<ActionResult<AiRecommendResponseDto>> Recommend([FromBody] AiRecommendRequestDto req, CancellationToken ct)
    {
        var result = await _mediator.Send(new AiRecommendQuery(req), ct);
        return Ok(result);
    }

    [HttpPost("recommendNearby")]
    public async Task<ActionResult<AiRecommendNearbyResponseDto>> RecommendNearby(
    [FromBody] AiRecommendNearbyRequestDto request,
    CancellationToken ct)
    {
        var result = await _mediator.Send(new AiRecommendNearbyQuery(request), ct);
        return Ok(result);
    }

}