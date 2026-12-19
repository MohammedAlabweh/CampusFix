using CampusFix.Api.Ai;
using CampusFix.Api.Data;
using CampusFix.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CampusFix.Api.Endpoints;

public static class ReportEndpoints
{
    const string NoRepair = "no_repair_needed";
    const string HelpMessage =
        "This doesn't sound like something that needs fixing, so no repair report was created. " +
        "The help assistant will suggest what to do.";

    public static void MapReportEndpoints(this IEndpointRouteBuilder app)
    {
        var reports = app.MapGroup("/api/reports").WithTags("Reports");

        reports.MapPost("/check", Check);
        reports.MapPost("/", Create);
        reports.MapGet("/", List);
        reports.MapGet("/mine", Mine);
        reports.MapGet("/{id:int}", Get);
        reports.MapPatch("/{id:int}", Update);
    }

    static string? Validate(NewReport r)
    {
        if (string.IsNullOrWhiteSpace(r.Description) || r.Description.Trim().Length < 3)
            return "Describe the problem in a few words.";
        if (r.Description.Length > 1000) return "Description is too long (1000 characters max).";
        if (string.IsNullOrWhiteSpace(r.Location)) return "Location is required.";
        if (string.IsNullOrWhiteSpace(r.ReporterId)) return "Reporter is required.";
        return null;
    }

    static IResult Bad(string field, string message) =>
        Results.ValidationProblem(new Dictionary<string, string[]> { [field] = [message] });

    static string AreaText(Area a) => a == Area.Halls ? "halls" : "campus";

    static Priority ParsePriority(string p) => p switch
    {
        "emergency" => Priority.Emergency,
        "urgent" => Priority.Urgent,
        _ => Priority.Routine,
    };

    /// <summary>Ask the AI about a description without saving anything.</summary>
    static async Task<IResult> Check(NewReport input, IAiClient ai, CancellationToken ct)
    {
        if (Validate(input) is { } error) return Bad("description", error);

        var d = await ai.ClassifyAsync(input.Description.Trim(), AreaText(input.Area), ct);
        if (d is null)   // AI down: no priority is shown; staff will set it (see Create)
            return Results.Ok(new CheckResult(false, "unclassified", null, DefaultTeam(input.Area),
                "staff will review within 8 hours", [], NeedsReview: true, AiAvailable: false, null));

        var noRepair = d.Category == NoRepair;
        return Results.Ok(new CheckResult(noRepair, d.Category, noRepair ? null : ParsePriority(d.Priority),
            d.Team, d.ResponseTarget, d.RulesFired, d.NeedsReview, AiAvailable: true,
            noRepair ? HelpMessage : null));
    }

    /// <summary>
    /// Save a report. The API asks the AI itself rather than trusting a priority
    /// sent by the app, so a client can't mark its own report as an emergency.
    /// </summary>
    static async Task<IResult> Create(NewReport input, IAiClient ai, CampusFixDb db, TimeProvider clock, CancellationToken ct)
    {
        if (Validate(input) is { } error) return Bad("description", error);

        var d = await ai.ClassifyAsync(input.Description.Trim(), AreaText(input.Area), ct);
        if (d?.Category == NoRepair && !input.SendToStaff)
            return Results.Problem(HelpMessage, statusCode: StatusCodes.Status422UnprocessableEntity, title: "No repair needed");

        // The student overrode "no repair needed": save it for a person to check, never block it.
        if (d?.Category == NoRepair) d = null;

        var now = clock.GetUtcNow().UtcDateTime;
        // No AI decision (AI down, or overridden): save as Urgent and flag it, so a person
        // looks within 8 hours rather than an unknown fault waiting 7 days.
        var priority = d is null ? Priority.Urgent : ParsePriority(d.Priority);
        var report = new Report
        {
            Description = input.Description.Trim(),
            Area = input.Area,
            Location = input.Location.Trim(),
            ReporterId = input.ReporterId.Trim(),
            Category = d?.Category ?? "unclassified",
            CategoryConfidence = d?.CategoryConfidence ?? 0,
            AiPriority = priority,
            Priority = priority,
            PriorityConfidence = d?.PriorityConfidence ?? 0,
            RulesFired = d?.RulesFired ?? [],
            NeedsReview = d?.NeedsReview ?? true,
            Team = d?.Team ?? DefaultTeam(input.Area),
            CreatedAt = now,
            UpdatedAt = now,
            DueBy = now + Report.ResponseTarget(priority),
        };
        db.Reports.Add(report);
        await db.SaveChangesAsync(ct);
        return Results.Created($"/api/reports/{report.Id}", ReportDto.From(report));
    }

    /// <summary>Dashboard queue: emergencies first, then urgent, then routine; oldest first within each.</summary>
    static async Task<List<ReportDto>> List(CampusFixDb db, string? team, ReportStatus? status, CancellationToken ct)
    {
        var q = db.Reports.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(team)) q = q.Where(r => r.Team == team);
        if (status is not null) q = q.Where(r => r.Status == status);
        var list = await q.ToListAsync(ct);
        return list
            .OrderBy(r => r.Status == ReportStatus.Fixed)   // fixed ones go to the bottom
            .ThenBy(r => r.Priority)
            .ThenBy(r => r.CreatedAt)
            .Select(ReportDto.From)
            .ToList();
    }

    static async Task<IResult> Mine(CampusFixDb db, string reporterId, CancellationToken ct)
    {
        var list = await db.Reports.AsNoTracking()
            .Where(r => r.ReporterId == reporterId)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);
        return Results.Ok(list.Select(ReportDto.From));
    }

    static async Task<IResult> Get(int id, CampusFixDb db, CancellationToken ct) =>
        await db.Reports.FindAsync([id], ct) is { } r ? Results.Ok(ReportDto.From(r)) : Results.NotFound();

    static async Task<IResult> Update(int id, ReportUpdate input, CampusFixDb db, TimeProvider clock, CancellationToken ct)
    {
        if (await db.Reports.FindAsync([id], ct) is not { } r) return Results.NotFound();
        if (input.StaffNote is { Length: > 500 })
            return Bad("staffNote", "Note is too long (500 characters max).");

        if (input.Priority is { } p && p != r.Priority)
        {
            r.Priority = p;
            r.DueBy = r.CreatedAt + Report.ResponseTarget(p);   // target follows the new priority
        }
        if (input.Status is { } s) r.Status = s;
        if (input.StaffNote is not null) r.StaffNote = input.StaffNote.Trim() is { Length: > 0 } n ? n : null;
        r.UpdatedAt = clock.GetUtcNow().UtcDateTime;

        await db.SaveChangesAsync(ct);
        return Results.Ok(ReportDto.From(r));
    }

    static string DefaultTeam(Area a) => a == Area.Halls ? "Accommodation Services" : "Estates";
}
