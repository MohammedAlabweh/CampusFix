using System.Text.Json;
using System.Text.Json.Serialization;
using CampusFix.Api.Ai;
using CampusFix.Api.Data;
using CampusFix.Api.Endpoints;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<CampusFixDb>(o =>
    o.UseNpgsql(builder.Configuration.GetConnectionString("CampusFix")));

builder.Services.AddHttpClient<IAiClient, AiClient>(c =>
{
    c.BaseAddress = new Uri(builder.Configuration["Ai:BaseUrl"] ?? "http://localhost:8000");
    c.Timeout = TimeSpan.FromSeconds(5);
});

builder.Services.AddSingleton(TimeProvider.System);

// JSON: camelCase fields, enums as snake_case text ("in_progress"), matching docs/api-contract.md.
builder.Services.ConfigureHttpJsonOptions(o =>
    o.SerializerOptions.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.SnakeCaseLower)));

// The Flutter app (web or simulator) and the dashboard call the API from other ports.
builder.Services.AddCors(o => o.AddDefaultPolicy(p => p
    .SetIsOriginAllowed(origin => new Uri(origin).IsLoopback)
    .AllowAnyHeader()
    .AllowAnyMethod()));

var app = builder.Build();

app.UseCors();

// Apply database migrations on start-up, so a fresh database is ready to use.
if (app.Configuration.GetValue("Database:MigrateOnStartup", true))
{
    using var scope = app.Services.CreateScope();
    scope.ServiceProvider.GetRequiredService<CampusFixDb>().Database.Migrate();
}

app.MapGet("/api/health", async (IAiClient ai, CancellationToken ct) =>
    Results.Ok(new { status = "ok", ai = await ai.IsUpAsync(ct) ? "up" : "down" }));

app.MapReportEndpoints();

app.Run();

public partial class Program;   // lets the tests start the API in memory
