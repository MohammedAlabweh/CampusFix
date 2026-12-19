using CampusFix.Api.Ai;
using CampusFix.Api.Data;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace CampusFix.Api.Tests;

/// <summary>Stands in for the Python AI service, so tests don't need it running.</summary>
public class FakeAi : IAiClient
{
    public bool Down { get; set; }

    public Task<bool> IsUpAsync(CancellationToken ct = default) => Task.FromResult(!Down);

    public Task<AiDecision?> ClassifyAsync(string text, string area, CancellationToken ct = default)
    {
        if (Down) return Task.FromResult<AiDecision?>(null);
        var team = area == "halls" ? "Accommodation Services" : "Estates";
        var t = text.ToLowerInvariant();
        AiDecision d =
            t.Contains("gas") ? new("safety", 0.6, "emergency", 0.5, ["gas smell"], team, "attend within 4 hours", false) :
            t.Contains("password") ? new("no_repair_needed", 0.8, "none", 0.8, [], "Help assistant", "no repair needed", false) :
            t.Contains("oven") ? new("kitchen_appliances", 0.7, "urgent", 0.6, [], team, "attend within 8 hours", false) :
            new("furniture_fittings", 0.3, "routine", 0.3, [], team, "within 7 days", true);
        return Task.FromResult<AiDecision?>(d);
    }
}

public class TestApi : WebApplicationFactory<Program>
{
    public FakeAi Ai { get; } = new();
    readonly string _db = Guid.NewGuid().ToString();

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseSetting("Database:MigrateOnStartup", "false");
        builder.ConfigureServices(services =>
        {
            services.RemoveAll<DbContextOptions<CampusFixDb>>();
            services.RemoveAll<IDbContextOptionsConfiguration<CampusFixDb>>();
            services.AddDbContext<CampusFixDb>(o => o.UseInMemoryDatabase(_db));
            services.RemoveAll<IAiClient>();
            services.AddSingleton<IAiClient>(Ai);
        });
    }
}
