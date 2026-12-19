# Student app

Flutter app for students. Built with an iOS look (frosted glass, large titles, pill buttons), matching the design prototype.

## First-time setup

The repo holds the app's code (`lib/`, `test/`). Generate the platform folders once:

```
cd app
flutter create --platforms=ios,android,web --project-name campusfix .
flutter pub get
```

`flutter create` only adds missing files. It does not overwrite `lib/`.

## Run it

Needs the .NET API on port 5080 and the AI service on port 8000 (see the root README).

```
flutter run -d web-server --web-port 8080   # then open http://localhost:8080
open -a Simulator && flutter run           # or a real iOS app in the iPhone simulator
```

Android emulator: `flutter run --dart-define=API_URL=http://10.0.2.2:5080`

## What works (PiP slice)

- Report a fault in your flat (pick the room) or in a campus building
- See what the AI understood before sending: priority, type of fault, team
- Emergency screen with safety steps and a call button when a safety rule fires
- "No repair needed" answers without creating a report
- My reports, and a live timeline that updates when staff change the status, plus their note

## Later

Sign-in with UWE account, QR scanning, photos, push notifications, help assistant answers.

## Tests

`flutter test`
