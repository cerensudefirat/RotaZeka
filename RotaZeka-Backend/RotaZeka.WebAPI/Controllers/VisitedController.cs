using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.Visited.MarkVisited;

namespace RotaZeka.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class VisitedController : ControllerBase
{
    private readonly ISender _sender;

    public VisitedController(ISender sender)
    {
        _sender = sender;
    }

    [Authorize]
    [HttpPost("{placeId:int}")]
    public async Task<ActionResult<string>> MarkVisited(int placeId)
    {
        var result = await _sender.Send(new MarkVisitedCommand(placeId));
        return Ok(result);
    }
}