# Staff dashboard

React (Vite + TypeScript) dashboard for Accommodation Services and Estates staff.

## Run it

Needs the .NET API running on port 5080 (see `api/README.md`).

```
cd dashboard
npm install
npm run dev
```

Open http://localhost:5173.

## What works (PiP slice)

- Live list of reports, emergencies first, refreshing every 5 seconds
- Filter by team (Accommodation Services or Estates)
- Summary of emergency, urgent, routine and "AI unsure" counts
- Time left against UWE's targets (4 hours, 8 hours, 7 days), overdue in red
- Click a report to see the AI's decision and change priority, status and the note to the student
- Changing the AI's priority is recorded (the API keeps `aiPriority` separate)

## Later

Staff sign-in, report detail page with photo, filters by building and status, map of campus.

## Tests

`npm test` (formatting of time left and category labels).
