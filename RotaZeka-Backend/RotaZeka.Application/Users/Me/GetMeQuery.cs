using MediatR;

namespace RotaZeka.Application.Users.Me;

public sealed record GetMeQuery() : IRequest<MeResponse>;