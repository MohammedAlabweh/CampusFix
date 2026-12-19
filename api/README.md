# API

.NET 10 (ASP.NET Core minimal API) with PostgreSQL through Entity Framework Core.

The app and the dashboard only talk to this API. It asks the Python AI service to classify each report, saves it, and serves the staff queue. Contract: `docs/api-contract.md`.

## Run it

Needs PostgreSQL running (Postgres.app on Mac) and the AI service on port 8000.

```
cd api
dotnet run --project CampusFix.Api
```

The API listens on http://localhost:5080. On first start it creates the `campusfix` database and its tables (EF Core migrations).

Connection string: `api/CampusFix.Api/appsettings.json` (`Host=localhost;Database=campusfix;Username=postgres`, which is Postgres.app's default). Override without editing the file:

```
ConnectionStrings__CampusFix="Host=localhost;Database=campusfix;Username=YOUR_MAC_USERNAME" dotnet run --project CampusFix.Api
```

## Tests

```
cd api
dotnet test
```

13 tests with a fake AI and an in-memory database: saving, emergencies, routing to Estates, "no repair needed", the AI being down, queue order, team filter, staff changes keeping the AI's priority, a student seeing only their own reports, and input checks.

## Design decisions worth explaining in the report

- **The API asks the AI itself** when a report is saved, instead of trusting a priority sent by the app, so a client can't mark its own report as an emergency.
- **If the AI is down, the report is still saved** (routine, flagged `needsReview`), so a student can always report a fault.
- **`aiPriority` is kept separate from `priority`**, so every staff change to the AI's decision is recorded. This measures how often staff disagree with the AI.
- **The due time follows UWE's targets** (4 h, 8 h, 7 days) and moves if staff change the priority.

## Database changes

After changing a model in `Models/`:

```
dotnet tool restore
dotnet ef migrations add DescribeTheChange --project CampusFix.Api -o Data/Migrations
```
