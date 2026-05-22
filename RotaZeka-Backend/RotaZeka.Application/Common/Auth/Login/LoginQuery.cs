using MediatR;

namespace RotaZeka.Application.Auth.Login;

public record LoginQuery(string Email, string Password) : IRequest<AuthResponseDto>;