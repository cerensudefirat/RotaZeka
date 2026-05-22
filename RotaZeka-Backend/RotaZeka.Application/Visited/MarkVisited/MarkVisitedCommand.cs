using MediatR;

namespace RotaZeka.Application.Visited.MarkVisited;

public record MarkVisitedCommand(int PlaceId) : IRequest<string>;