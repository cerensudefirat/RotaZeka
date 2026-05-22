namespace RotaZeka.Application.AI.Recommend;

public sealed class AiRecommendRequestDto
{
    public string Text { get; set; } = "";
    public int? CityId { get; set; } // sende City Id int ise int yap
    public int Limit { get; set; } = 8;
}