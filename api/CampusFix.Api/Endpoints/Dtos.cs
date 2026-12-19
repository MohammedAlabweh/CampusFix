using CampusFix.Api.Models;

namespace CampusFix.Api.Endpoints;

/// <param name="SendToStaff">
/// The student says "send it anyway" after the AI judged no repair was needed.
/// The report is saved for a person to check, so a genuine fault is never blocked by the AI.
/// </param>
public record NewReport(string Description, Area Area, string Location, string ReporterId, bool SendToStaff = false);

public record ReportUpdate(ReportStatus? Status, Priority? Priority, string? StaffNote);

/// <summary>What the app shows before the student presses Send.</summary>
public record CheckResult(
    bool NoRepairNeeded,
    string Category,
    Priority? Priority,
    string Team,
    string ResponseTarget,
    List<string> RulesFired,
    bool NeedsReview,
    bool AiAvailable,
    string? HelpMessage);

public record ReportDto(
    int Id, string Reference, string Description, Area Area, string Location,
    string Category, double CategoryConfidence, Priority AiPriority, Priority Priority,
    double PriorityConfidence, List<string> RulesFired, bool NeedsReview, string Team,
    ReportStatus Status, string? StaffNote, DateTime CreatedAt, DateTime UpdatedAt, DateTime DueBy)
{
    public static ReportDto From(Report r) => new(
        r.Id, r.Reference, r.Description, r.Area, r.Location, r.Category, r.CategoryConfidence,
        r.AiPriority, r.Priority, r.PriorityConfidence, r.RulesFired, r.NeedsReview, r.Team,
        r.Status, r.StaffNote, r.CreatedAt, r.UpdatedAt, r.DueBy);
}
