using CampusFix.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace CampusFix.Api.Data;

public class CampusFixDb(DbContextOptions<CampusFixDb> options) : DbContext(options)
{
    public DbSet<Report> Reports => Set<Report>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        var report = model.Entity<Report>();
        report.ToTable("reports");
        report.Ignore(r => r.Reference);
        report.Property(r => r.Description).HasMaxLength(1000);
        report.Property(r => r.Location).HasMaxLength(200);
        report.Property(r => r.ReporterId).HasMaxLength(20);
        report.Property(r => r.Category).HasMaxLength(40);
        report.Property(r => r.Team).HasMaxLength(60);
        report.Property(r => r.StaffNote).HasMaxLength(500);

        // Store enums as readable text ("Emergency"), not numbers.
        report.Property(r => r.Area).HasConversion<string>().HasMaxLength(10);
        report.Property(r => r.Priority).HasConversion<string>().HasMaxLength(10);
        report.Property(r => r.AiPriority).HasConversion<string>().HasMaxLength(10);
        report.Property(r => r.Status).HasConversion<string>().HasMaxLength(12);

        report.HasIndex(r => r.ReporterId);
        report.HasIndex(r => new { r.Status, r.Priority });
    }
}
