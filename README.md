# CaptainLink

Coach–client gym app (GUC CSEN1114, Winter 2026). In Egypt, clients call their personal trainer "Captain".
The coach builds plans and logs sessions; the client sees the plan, every logged set and their progress **live**. Arabic + English, light + dark.

- **Coach:** invite clients (QR code or email), client list with weekly progress rings, plan builder, live coached sessions, assessments, session packages, chat, AI weekly summary (Pro).
- **Client:** today's workout, live session view, progress (level ups, personal bests, trends), private progress photos, chat.
- Spec: [docs/SPEC.md](docs/SPEC.md) · Technical report: [docs/REPORT.md](docs/REPORT.md) · Demo script: [docs/DEMO_SCRIPT.md](docs/DEMO_SCRIPT.md)

## Tech stack

| Part | Used |
|---|---|
| App | Flutter 3.47 / Dart 3.13, Material 3, Android |
| State | Provider + StreamProvider |
| Navigation | go_router (redirect guards by sign-in and role) |
| Auth + database | Firebase Auth, Cloud Firestore (+ security rules) |
| Push | Firebase Cloud Messaging (HTTP v1) |
| Files + server code | Supabase Storage and Edge Functions (Firebase Spark plan has no Storage / Functions) |
| AI | Google Gemini, called only from a Supabase Edge Function |
| REST API | ExerciseDB open API (exercise library) |
| Local | SharedPreferences (settings, cached library), Firestore offline cache |

## Run it (the existing project)

Needs: Flutter 3.47+, Android Studio with an emulator **that has Google Play** (FCM needs Google Play services), Git.

```powershell
git clone <this repo>
cd captain_link
flutter pub get
flutter run
```

The Firebase and Supabase **client** configs are already in the repo (`lib/firebase_options.dart`, `android/app/google-services.json`, `lib/app/supabase_config.dart`). They are public by design: they only say *which* project to talk to. Who may read or write what is decided on the server, by `firestore.rules` and `supabase/storage_policies.sql`.

Demo accounts (one coach, two clients) are given to the graders separately. Never commit passwords.

## Set it up on your own projects

1. **Firebase** (Spark plan is enough): create a project, enable **Email/Password** sign-in and **Cloud Firestore**, then:
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   firebase deploy --only firestore:rules
   ```
2. **Supabase** (free plan): create a project, then
   - Authentication → Third-party auth → add **Firebase** with your Firebase project id (Supabase then trusts Firebase ID tokens; there is no second login).
   - SQL editor → run [supabase/storage_policies.sql](supabase/storage_policies.sql) (creates the private buckets and their policies).
   - Put your project URL and **publishable** key in `lib/app/supabase_config.dart`. Never the secret / service-role key.
3. **Edge Functions** ([supabase/functions](supabase/functions)): set the secrets, then deploy:
   ```powershell
   npx supabase secrets set GEMINI_API_KEY=<your key> FCM_SERVICE_ACCOUNT=<service account JSON>
   npx supabase functions deploy push --no-verify-jwt
   npx supabase functions deploy summary --no-verify-jwt
   ```
   `--no-verify-jwt` because the functions check the **Firebase** ID token themselves. `FCM_SERVICE_ACCOUNT` is a Firebase service-account JSON with the Firebase Cloud Messaging role. Optional secret: `GEMINI_MODEL` (default `gemini-3.5-flash-lite`).

### Secrets: where they live

| Secret | Where | In the app or Git? |
|---|---|---|
| Gemini API key | Supabase secret `GEMINI_API_KEY` | Never |
| FCM service account | Supabase secret `FCM_SERVICE_ACCOUNT` | Never |
| Supabase service-role key | Not used anywhere | Never |
| Firebase / Supabase client config | In the app | Yes: public identifiers, protected by rules |

## Tests

```powershell
flutter test
```
85 Dart tests: models, session logic (level up, suggested day, 24 h lock, live "up next", best set and volume), week maths, progress, redirect guards, plan editor (saved-day copies, warm-up/cool-down), the inline number cell, title case, assessments, and widget tests for loading/empty/error states, dark mode, Arabic RTL and the responsive shell.

```powershell
firebase emulators:exec --only firestore "npm --prefix test_rules test"
```
49 security-rules tests against the local Firestore emulator (port 8085): allowed and denied cases for every collection, tier limit, pause/resume counter, packages, assessments, chat (including the progress-photo card), photos, saved workouts. Run `npm --prefix test_rules install` once first.

```powershell
npx deno@2 test supabase/functions/summary/facts_test.ts
```
Tests for the AI summary's fact counting (sessions vs target, level ups, stalled exercises).

```powershell
dart analyze
```
Must print `No issues found!`.

## Folder map

```
lib/
  main.dart          Firebase + Supabase init, providers, router
  app/               router, theme, localization (ARB files: en, ar)
  models/            plain Dart classes with fromMap / toMap
  services/          the only code that talks to Firestore, Storage, APIs
  providers/         ChangeNotifiers (session, settings, library, plan editor)
  screens/           auth / coach / client / shared
  widgets/           reusable UI
supabase/functions/  push (FCM) and summary (Gemini) Edge Functions
firestore.rules      database security rules
test/, test_rules/   Dart tests, security-rules tests
docs/                spec, build plan, learning log, report, demo script
```
