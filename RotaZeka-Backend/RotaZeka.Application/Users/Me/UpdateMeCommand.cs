using MediatR;

namespace RotaZeka.Application.Users.Me;

public sealed record UpdateMeCommand(UpdateMeRequest Request) : IRequest;