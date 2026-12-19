using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;

namespace CampusFix.Api.Tests;

public class ReportTests : IDisposable
{
    readonly TestApi _api = new();
    readonly HttpClient _http;

    public ReportTests() => _http = _api.CreateClient();
    public void Dispose() => _api.Dispose();

    static object Report(string text, string area = "halls") => new
    {
        description = text,
        area,
        location = "Wallscourt Park · Block 7 · Flat 3 · Kitchen",
        reporterId = "24000000",
    };

    async Task<JsonNode> Create(string text, string area = "halls")
    {
        var res = await _http.PostAsJsonAsync("/api/reports", Report(text, area));
        Assert.Equal(HttpStatusCode.Created, res.StatusCode);
        return (await res.Content.ReadFromJsonAsync<JsonNode>())!;
    }

    [Fact]
    public async Task Gas_report_is_saved_as_emergency_with_four_hour_target()
    {
        var r = await Create("i can smell gas in the kitchen");
        Assert.Equal("emergency", (string)r["priority"]!);
        Assert.Equal("emergency", (string)r["aiPriority"]!);
        Assert.Equal("gas smell", (string)r["rulesFired"]![0]!);
        Assert.Equal("new", (string)r["status"]!);
        Assert.StartsWith("CF-", (string)r["reference"]!);
        var created = (DateTime)r["createdAt"]!;
        Assert.Equal(TimeSpan.FromHours(4), (DateTime)r["dueBy"]! - created);
    }

    [Fact]
    public async Task Campus_report_goes_to_estates()
    {
        var r = await Create("the oven is broken", "campus");
        Assert.Equal("Estates", (string)r["team"]!);
    }

    [Fact]
    public async Task Check_does_not_save_anything()
    {
        var res = await _http.PostAsJsonAsync("/api/reports/check", Report("the oven won't turn on"));
        var c = (await res.Content.ReadFromJsonAsync<JsonNode>())!;
        Assert.Equal("urgent", (string)c["priority"]!);
        Assert.False((bool)c["noRepairNeeded"]!);
        var all = await _http.GetFromJsonAsync<JsonArray>("/api/reports");
        Assert.Empty(all!);
    }

    [Fact]
    public async Task No_repair_needed_is_answered_but_not_saved()
    {
        var check = await (await _http.PostAsJsonAsync("/api/reports/check", Report("i forgot my password")))
            .Content.ReadFromJsonAsync<JsonNode>();
        Assert.True((bool)check!["noRepairNeeded"]!);
        Assert.NotNull((string?)check["helpMessage"]);

        var res = await _http.PostAsJsonAsync("/api/reports", Report("i forgot my password"));
        Assert.Equal(HttpStatusCode.UnprocessableEntity, res.StatusCode);
    }

    [Fact]
    public async Task Report_is_still_saved_when_the_ai_is_down()
    {
        _api.Ai.Down = true;
        var r = await Create("the oven won't turn on");
        Assert.Equal("urgent", (string)r["priority"]!);     // unknown faults get looked at within 8 h
        Assert.True((bool)r["needsReview"]!);
        Assert.Equal("Accommodation Services", (string)r["team"]!);
        Assert.Equal(TimeSpan.FromHours(8), (DateTime)r["dueBy"]! - (DateTime)r["createdAt"]!);
    }

    [Fact]
    public async Task Check_shows_no_priority_when_the_ai_is_down()
    {
        _api.Ai.Down = true;
        var c = await (await _http.PostAsJsonAsync("/api/reports/check", Report("the oven won't turn on")))
            .Content.ReadFromJsonAsync<JsonNode>();
        Assert.False((bool)c!["aiAvailable"]!);
        Assert.Null(c["priority"]);
    }

    [Fact]
    public async Task Student_can_send_a_no_repair_report_to_staff_anyway()
    {
        var res = await _http.PostAsJsonAsync("/api/reports", new
        {
            description = "i forgot my password", area = "campus", location = "Library", reporterId = "24000000",
            sendToStaff = true,
        });
        Assert.Equal(HttpStatusCode.Created, res.StatusCode);
        var r = (await res.Content.ReadFromJsonAsync<JsonNode>())!;
        Assert.True((bool)r["needsReview"]!);
        Assert.Equal("unclassified", (string)r["category"]!);
        Assert.Equal("Estates", (string)r["team"]!);
    }

    [Fact]
    public async Task Queue_puts_emergencies_first_and_fixed_last()
    {
        var chair = await Create("my chair wobbles");
        await Create("the oven won't turn on");
        await Create("i can smell gas");
        await _http.PatchAsJsonAsync($"/api/reports/{chair["id"]}", new { status = "fixed" });

        var list = (await _http.GetFromJsonAsync<JsonArray>("/api/reports"))!;
        Assert.Equal(["emergency", "urgent", "routine"], list.Select(r => (string)r!["priority"]!));
        Assert.Equal("fixed", (string)list[^1]!["status"]!);
    }

    [Fact]
    public async Task Filter_by_team()
    {
        await Create("the oven won't turn on", "halls");
        await Create("the oven won't turn on", "campus");
        var list = await _http.GetFromJsonAsync<JsonArray>("/api/reports?team=Estates");
        Assert.Single(list!);
    }

    [Fact]
    public async Task Staff_can_change_priority_but_ai_priority_is_kept()
    {
        var r = await Create("the oven won't turn on");
        var res = await _http.PatchAsJsonAsync($"/api/reports/{r["id"]}",
            new { priority = "emergency", status = "in_progress", staffNote = "On the way" });
        var u = (await res.Content.ReadFromJsonAsync<JsonNode>())!;
        Assert.Equal("emergency", (string)u["priority"]!);
        Assert.Equal("urgent", (string)u["aiPriority"]!);
        Assert.Equal("in_progress", (string)u["status"]!);
        Assert.Equal("On the way", (string)u["staffNote"]!);
        Assert.Equal(TimeSpan.FromHours(4), (DateTime)u["dueBy"]! - (DateTime)u["createdAt"]!);
    }

    [Fact]
    public async Task Student_sees_only_their_own_reports()
    {
        await Create("the oven won't turn on");
        await _http.PostAsJsonAsync("/api/reports", new
        {
            description = "the oven won't turn on", area = "halls", location = "Flat 9", reporterId = "99999999",
        });
        var mine = await _http.GetFromJsonAsync<JsonArray>("/api/reports/mine?reporterId=24000000");
        Assert.Single(mine!);
    }

    [Theory]
    [InlineData("")]
    [InlineData("a")]
    public async Task Too_short_descriptions_are_rejected(string text)
    {
        var res = await _http.PostAsJsonAsync("/api/reports", Report(text));
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }

    [Fact]
    public async Task Unknown_report_is_404()
    {
        Assert.Equal(HttpStatusCode.NotFound, (await _http.GetAsync("/api/reports/999")).StatusCode);
    }

    [Fact]
    public async Task Health_reports_ai_status()
    {
        _api.Ai.Down = true;
        var h = await _http.GetFromJsonAsync<JsonNode>("/api/health");
        Assert.Equal("down", (string)h!["ai"]!);
    }
}
