# Run the CampusFix demo

Four parts, each in its own terminal tab (VS Code: Terminal → New Terminal, or the **+** in the terminal panel).

## One-time setup

1. Install: Python, Flutter, **.NET 10 SDK**, **Node.js LTS**, **Postgres.app** (open it, click Initialize).
2. In the repo folder:
   ```
   python3 -m venv .venv && source .venv/bin/activate
   pip install -r ai/requirements.txt
   python ai/scripts/train_baseline.py
   (cd dashboard && npm install)
   (cd app && flutter create --platforms=ios,android,web --project-name campusfix . && flutter pub get)
   ```

## Every time

Make sure Postgres.app is running (elephant icon in the menu bar), then:

| Tab | Commands | Check |
| --- | --- | --- |
| 1. AI | `source .venv/bin/activate`<br>`uvicorn campusfix_ai.api:app --app-dir ai` | http://127.0.0.1:8000/docs |
| 2. API | `cd api`<br>`dotnet run --project CampusFix.Api` | http://localhost:5080/api/health shows `"ai":"up"` |
| 3. Dashboard | `cd dashboard`<br>`npm run dev` | http://localhost:5173 |
| 4. App | `cd app`<br>`flutter run -d web-server --web-port 8080` | open http://localhost:8080 in Chrome |

Stop any of them with **Control + C**.

## The demo (about 2 minutes)

1. **App:** Report a fault in my flat → Kitchen → type *"the oven in our kitchen won't turn on"* → Check my report. It shows **Urgent · Kitchen appliance · Accommodation Services**. Send.
   (The shorter *"the oven won't turn on"* comes back **Routine**, flagged as low confidence: the model is weak on very short text. Good to mention as a limitation, but not for the main demo.)
2. **Dashboard:** the report appears within 5 seconds, with 8 hours to fix.
3. **App:** report *"I can smell gas near the cooker"*. The red emergency screen appears with safety steps and the reason (safety rule "gas smell"). Send it.
4. **Dashboard:** the gas report jumps to the **top**, in red, with 4 hours left.
5. **Dashboard:** open the oven report → Status **In progress**, note *"A technician will visit this afternoon"* → Save.
6. **App:** open the oven report. The timeline moves to *In progress* and shows the note.
7. Optional: *"I forgot my password"* → **No repair needed**, and no report is created. The student can still press *"Something really is broken"*, which sends it to staff flagged for review.

## If something goes wrong

- `flutter run` on Chrome stuck on *"Waiting for connection from debug service"* → stop it and use `flutter run -d web-server --web-port 8080`, then open http://localhost:8080 yourself.
- Phone-sized view in Chrome: ⌥⌘I → device toolbar icon → pick an iPhone. For a real iOS app: `open -a Simulator`, then `flutter run` and pick the iPhone.

- Dashboard says it can't reach the API → tab 2 isn't running.
- Health shows `"ai":"down"` → tab 1 isn't running. Reports still save, as Urgent and flagged for review, and the app shows no AI priority.
- API error about the database → open Postgres.app. If your Postgres user isn't `postgres`, see `api/README.md`.
- Android emulator can't connect → `flutter run --dart-define=API_URL=http://10.0.2.2:5080`.
