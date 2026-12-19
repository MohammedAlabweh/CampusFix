using System.Net.Http.Json;
using System.Text.Json.Serialization;

namespace CampusFix.Api.Ai;

/// <summary>The decision returned by the Python AI service (POST /classify).</summary>
public record AiDecision(
    string Category,
    [property: JsonPropertyName("category_confidence")] double CategoryConfidence,
    string Priority,
    [property: JsonPropertyName("priority_confidence")] double PriorityConfidence,
    [property: JsonPropertyName("rules_fired")] List<string> RulesFired,
    string Team,
    [property: JsonPropertyName("response_target")] string ResponseTarget,
    [property: JsonPropertyName("needs_review")] bool NeedsReview);

public interface IAiClient
{
    /// <summary>Returns null if the AI service can't be reached.</summary>
    Task<AiDecision?> ClassifyAsync(string text, string area, CancellationToken ct = default);
    Task<bool> IsUpAsync(CancellationToken ct = default);
}

public class AiClient(HttpClient http, ILogger<AiClient> log) : IAiClient
{
    public async Task<AiDecision?> ClassifyAsync(string text, string area, CancellationToken ct = default)
    {
        try
        {
            var res = await http.PostAsJsonAsync("/classify", new { text, area }, ct);
            res.EnsureSuccessStatusCode();
            return await res.Content.ReadFromJsonAsync<AiDecision>(ct);
        }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException)
        {
            log.LogWarning(e, "AI service unavailable");
            return null;
        }
    }

    public async Task<bool> IsUpAsync(CancellationToken ct = default)
    {
        try { return (await http.GetAsync("/health", ct)).IsSuccessStatusCode; }
        catch (Exception e) when (e is HttpRequestException or TaskCanceledException) { return false; }
    }
}
