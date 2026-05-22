using MediatR;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.Auth;
using RotaZeka.Application.Auth.Login;
using RotaZeka.Application.Auth.Register;

namespace RotaZeka.WebAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly ISender _sender;
    public AuthController(ISender sender) => _sender = sender;

    [HttpPost("register")]
    public async Task<ActionResult<AuthResponseDto>> Register([FromBody] RegisterCommand cmd)
        => Ok(await _sender.Send(cmd));

    [HttpPost("login")]
    public async Task<ActionResult<AuthResponseDto>> Login([FromBody] LoginQuery q)
        => Ok(await _sender.Send(q));
}