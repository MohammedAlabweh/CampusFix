# API contract (PiP slice, v0.1)

How the three parts talk to each other.

```
Flutter app ──► .NET API (port 5080) ──► Python AI service (port 8000)
                    │
                PostgreSQL
                    ▲
React dashboard ────┘
```

The app and the dashboard only ever talk to the .NET API. Only the .NET API talks to the AI service and the database.

## Report

| Field | Type | Notes |
| --- | --- | --- |
| `id` | int | Database id |
| `reference` | string | Shown to people, e.g. `CF-1042` |
| `description` | string | The student's words (3–1000 characters) |
| `area` | `halls` \| `campus` | |
| `location` | string | e.g. `Wallscourt Park · Block 7 · Flat 3 · Kitchen` |
| `reporterId` | string | Student number (demo only; real sign-in later) |
| `category` | string | From the AI, e.g. `kitchen_appliances` |
| `categoryConfidence` | number | 0–1 |
| `aiPriority` | `emergency` \| `urgent` \| `routine` | What the AI decided (after safety rules). Never changes |
| `priority` | `emergency` \| `urgent` \| `routine` | Current priority. Staff can change it |
| `priorityConfidence` | number | 0–1 |
| `rulesFired` | string[] | Safety rules that forced Emergency |
| `needsReview` | bool | AI unsure, or the AI service was down |
| `team` | string | `Accommodation Services` or `Estates` |
| `status` | `new` \| `assigned` \| `in_progress` \| `fixed` | |
| `staffNote` | string? | Message for the student |
| `createdAt`, `updatedAt` | ISO date-time (UTC) | |
| `dueBy` | ISO date-time | `createdAt` + 4 h / 8 h / 7 days, from UWE's repair standards |

Keeping `aiPriority` and `priority` separate means every staff change to the AI's decision is recorded. That is evidence for the evaluation (how often staff disagree with the AI).

## Endpoints

| Method | Path | Used by | What it does |
| --- | --- | --- | --- |
| GET | `/api/health` | all | Is the API up, and can it reach the AI service? |
| POST | `/api/reports/check` | app | Ask the AI about a description **without saving**. Returns the decision, or `noRepairNeeded: true` with help text |
| POST | `/api/reports` | app | Save a report (the API asks the AI again, so a client can't fake the priority) |
| GET | `/api/reports?team=&status=` | dashboard | Open reports, emergencies first, then urgent, then routine; oldest first within each |
| GET | `/api/reports/{id}` | both | One report |
| GET | `/api/reports/mine?reporterId=` | app | A student's own reports |
| PATCH | `/api/reports/{id}` | dashboard | Change `status`, `priority` and/or `staffNote` |

Body for `check` and `create`:

```json
{ "description": "i can smell gas in the kitchen", "area": "halls",
  "location": "Wallscourt Park · Block 7 · Flat 3 · Kitchen", "reporterId": "24000000" }
```

## If the AI service is down

The report is still saved, as `routine` with `needsReview: true`, so a student can always report a fault. Staff see it flagged on the dashboard.

## Not in this slice

Sign-in, photos, QR codes, buildings and rooms tables, notifications, the help assistant's answers (the app shows a fixed message for now).
