using MediatR;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.Places.Queries.GetPlaceDetail;

namespace RotaZeka.WebAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public sealed class PlacesController : ControllerBase
    {
        private readonly ISender _sender;

        public PlacesController(ISender sender)
        {
            _sender = sender;
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetPlaceDetail([FromRoute] int id, CancellationToken cancellationToken)
        {
            var result = await _sender.Send(new GetPlaceDetailQuery(id), cancellationToken);
            return Ok(result);
        }
    }
}