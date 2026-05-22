using MediatR;
using Microsoft.AspNetCore.Mvc;
using RotaZeka.Application.Cities.Queries.GetCities;
using RotaZeka.Application.Cities.Queries.GetCityDetail;

namespace RotaZeka.WebAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class CitiesController : ControllerBase
    {
        private readonly ISender _sender;

        public CitiesController(ISender sender)
        {
            _sender = sender;
        }

        [HttpGet]
        public async Task<IActionResult> GetCities(CancellationToken cancellationToken)
        {
            var result = await _sender.Send(new GetCitiesQuery(), cancellationToken);
            return Ok(result);
        }

        [HttpGet("{id:int}")]
        public async Task<IActionResult> GetCityDetail([FromRoute] int id, CancellationToken cancellationToken)
        {
            var result = await _sender.Send(new GetCityDetailQuery(id), cancellationToken);
            return Ok(result);
        }
    }
}