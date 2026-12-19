namespace CampusFix.Api.Models;

public enum Priority { Emergency, Urgent, Routine }      // order = sort order on the dashboard

public enum ReportStatus { New, Assigned, InProgress, Fixed }

public enum Area { Halls, Campus }

/// <summary>One fault reported by a student.</summary>
public class Report
{
    public int Id { get; set; }
    public string Reference => $"CF-{1000 + Id}";

    public required string Description { get; set; }
    public Area Area { get; set; }
    public required string Location { get; set; }
    public required string ReporterId { get; set; }

    // What the AI decided. AiPriority never changes, so staff changes can be measured.
    public required string Category { get; set; }
    public double CategoryConfidence { get; set; }
    public Priority AiPriority { get; set; }
    public double PriorityConfidence { get; set; }
    public List<string> RulesFired { get; set; } = [];
    public bool NeedsReview { get; set; }
    public required string Team { get; set; }

    // What staff can change.
    public Priority Priority { get; set; }
    public ReportStatus Status { get; set; } = ReportStatus.New;
    public string? StaffNote { get; set; }

    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public DateTime DueBy { get; set; }

    /// <summary>UWE repairs service standards: emergency 4 h, urgent 8 h, routine 7 days.</summary>
    public static TimeSpan ResponseTarget(Priority p) => p switch
    {
        Priority.Emergency => TimeSpan.FromHours(4),
        Priority.Urgent => TimeSpan.FromHours(8),
        _ => TimeSpan.FromDays(7),
    };
}
