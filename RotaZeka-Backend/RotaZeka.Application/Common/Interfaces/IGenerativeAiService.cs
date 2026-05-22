namespace RotaZeka.Application.Common.Interfaces;

public interface IGenerativeAiService
{
    Task<string> GenerateJsonAsync(string prompt, object responseSchema, CancellationToken ct);
}