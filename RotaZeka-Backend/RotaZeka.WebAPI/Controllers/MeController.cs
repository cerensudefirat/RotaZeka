using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.Users.Me;

namespace RotaZeka.Api.Controllers;

[ApiController]
[Route("api/me")]
[Authorize]
public sealed class MeController : ControllerBase
{
    private readonly IMediator _mediator;
    public MeController(IMediator mediator) => _mediator = mediator;

    [HttpGet]
    public async Task<ActionResult<MeResponse>> Get(CancellationToken ct)
        => Ok(await _mediator.Send(new GetMeQuery(), ct));

    [HttpPut]
    public async Task<IActionResult> Update([FromBody] UpdateMeRequest req, CancellationToken ct)
    {
        await _mediator.Send(new UpdateMeCommand(req), ct);
        return NoContent();
    }
}