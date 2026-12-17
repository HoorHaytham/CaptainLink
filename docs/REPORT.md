# CaptainLink: technical report

GUC CSEN1114 Mobile Application Development, Winter 2026 · Hoor Haytham (solo) · Dec 15, 2026

## 1. The app

Personal trainers in Egypt ("Captains") track clients in paper notebooks or spreadsheets sent over WhatsApp. CaptainLink connects a coach with their clients. The coach invites a client, builds a plan, and logs sessions; the client sees each set appear live, their weekly goal, level ups and progress. Coaches pay a monthly tier: Free (3 clients), Pro 299 EGP (15 clients, adds AI summaries, assessments and packages), Studio 699 (40), Unlimited 1,199. Clients are free. Pro works out at about 20 EGP per client a month, less than one session. A coach who stops paying is never cut off: extra clients are paused (read-only), not deleted.

Two roles, chosen at sign-up: **Coach** and **Client**. A coach–client **link** is either *in-gym* (the coach logs coached sessions; the client never sees the full plan, so they can't take it and stop renewing) or *remote* (the client follows the plan and logs their own workouts).

## 2. Architecture

```
 Flutter app (Android)
   screens/ ── read ──> providers/ (ChangeNotifier, StreamProvider)
       │                    │
       └──── call ────> services/  (the only code that talks to the backend)
                            │
   ┌────────────────────────┼─────────────────────────────┬────────────────────┐
   Firebase Auth      Cloud Firestore               Supabase Storage      Supabase Edge Functions
   (who you are)      (data, live streams,          (photos, voice,       push    → FCM HTTP v1
                       security rules)               reports; private      summary → Gemini
                                                     buckets + policies)   (hold the secrets)
                                                                           ExerciseDB + PubMed REST APIs
```

- **Layers.** `models/` are plain classes with `fromMap`/`toMap`. `services/` hold every Firestore / Storage / HTTP call, so no screen builds a query. `providers/` hold app state. Screens only display it and call services.
- **State (Provider).** A `MultiProvider` at the root provides the services and three ChangeNotifiers: `SessionProvider` (auth user + their `users/{uid}` doc, live), `SettingsProvider` (theme, language, saved in SharedPreferences), `LibraryProvider` (exercise list with cache) and `ResearchProvider` (newest studies with cache).
- **Live data (StreamProvider).** The coach's client list is a `StreamProvider` over `links where coachId == me`, so a client accepting an invite on their phone makes a new row appear. The live session is a `StreamProvider<Workout?>` over one workout document: every ticked set on one phone redraws the other phone. Errors are wrapped in `AsyncSnapshot` (`catchError`) so a failed stream shows an error with Retry instead of throwing.
- **Navigation.** go_router with one `redirect` guard: signed out → login; a coach can't open client pages and the other way round (unit tested). `StatefulShellRoute` keeps each bottom tab's history. Routes carry parameters (`/coach/clients/:linkId/session/:workoutId`), and push notifications open a route.
- **Responsive.** A `LayoutBuilder` check: the bar moves to the side only when the screen is at least 600 dp wide **and** sideways (`AdaptiveShell.sideBar`); a tablet held upright keeps the bottom bar, like a big phone. Content is capped at 840 dp, and on wide screens the client page's tabs spread across the full width instead of scrolling. Both layouts keep one widget tree, so rotating never resets a screen. Arabic flips every layout right-to-left.
- **Guided tour.** After the first-run intro, a spotlight tour walks the user through the real screens (coach: clients, filters, library, chat, research; client: home, joining a coach). Each stop is a `GlobalKey` on the real widget: the tour switches tab with go_router, waits until that tab is really on screen (`TickerMode`), measures the widget, and paints a dim layer with a hole over it in the root `Overlay`. Stops whose widget isn't on screen (e.g. no "Start session" yet) are skipped. A `tour_seen_<uid>` flag in SharedPreferences means it runs once; Profile offers "Take the tour" only until then.

## 3. Data model (Firestore)

| Path | Holds | Notes |
|---|---|---|
| `users/{uid}` | name, role, photoUrl, lang, tier, activeClientCount, fcmTokens | Role fixed at sign-up |
| `invites/{id}` | coachId, type, weeklyTarget, weekStart, email?, status | The QR code holds the id |
| `links/{coachId_clientId}` | type, status, weeklyTarget, weekStart, nextSession, package | **The id is the pair**, so "are these two linked?" is one lookup |
| `links/{id}/workouts/{id}` | day, sets [{exercise, kg, reps/seconds, levelUp}], live {next set, rest end}, loggedBy, createdAt, finishedAt, edited | Nested, so membership comes from the path |
| `links/{id}/assessments/{id}` | date, results {metric: value}, custom, note, filePath, photoPaths | Nested like workouts |
| `plans/{linkId}` | version, updatedAt, days [{name, warmup […], exercises […], cooldown […]}]; each exercise may carry the coach's own steps + a show/hide switch | Saved with a transaction (version + 1), which also sets sessions per week = number of days |
| `chats/{linkId}/messages/{id}` | senderId, type (text, image, voice, sessionTime, workoutDay, photo, nudge), payload | A photo card is only written by the client; a nudge (check-in) card only by the coach |
| `photos/{id}` | clientId, coachId, path, sharedWithCoach | Private unless shared |
| `summaries/{linkId}_{week}` | AI text | Written only by the server |
| `library/{coachId}/exercises/{id}` | custom exercises: name, body part (from the list or typed) | Private to the coach |
| `library/{coachId}/edits/{exerciseId}` | the coach's changes to any exercise: name, photo, steps, note, video link, uploaded clip | The public library never changes; the coach's version wins on their screens and in their clients' plans |
| `library/{coachId}/workouts/{id}` | saved days and stretch sets: name, kind (day, warmup, cooldown), exercises | Private to the coach; plans get a copy |

Files live in private Supabase buckets (`avatars`, `progress`, `chat`, `assessments`, `videos` for coach clips up to 1 min / 50 MB), opened through 1-hour signed URLs. Folder names carry the uid or link id, so the storage policies can check access from the path.

## 4. Security

All checks run on the server, so an edited app can't skip them. **62 rules tests** run against the local emulator.
- Only the two people in a link can read it, its workouts, chat and assessments. In-gym clients can't read `plans`.
- A workout is written only by its logger, editable for 24 h; after Finish, edits are marked "Edited".
- A **paused** link is read-only everywhere (sessions, chat, plan, assessments).
- **Tier limit without a server:** accepting an invite is one batch (create link + mark invite accepted + coach counter +1). The rules compare the coach doc before (`get`) and after (`getAfter`) the batch and refuse it if the coach is full. Pause/resume moves the counter by exactly 1 in the same batch as the link status.
- A client may only flip `confirmed` on an existing session time or package; the shape is checked so one user can't write data that crashes the other user's app.
- Storage policies trust the Firebase ID token (Supabase third-party auth) and allow only the right folders.

## 5. API integrations

- **ExerciseDB (REST, `http`).** Paged list + search of exercises with GIFs. The list is cached in SharedPreferences: the app shows the cache first, then updates; without signal it keeps the cache and says so. A request counter stops a slow old answer from overwriting a newer search.
- **PubMed E-utilities (REST, no key).** The coach's Research tab: `esearch` finds the newest exercise and health studies, `esummary` returns title, journal and date. Shown cached first (SharedPreferences), pull to refresh; a tap opens the paper on PubMed (`url_launcher`).
- **Supabase Edge Function `push` → FCM HTTP v1.** The Spark plan has no Cloud Functions, so the app calls this function right after a write, with only `{linkId, kind, id}`. The function verifies the caller's Firebase ID token, re-reads the real document, checks that the caller is a member, the link is active and the event is new (server timestamps), then sends the push in the receiver's language. Taps open the related screen (app open, in background, or closed). Pushes: chat message, session-time card and confirmation, workout finished, photo shared, nudge, AI summary ready.
- **Supabase Storage.** Avatars, progress photos, chat images and voice notes, assessment reports, coach exercise videos.

## 6. AI: weekly client summary (Pro)

The coach taps "Write this week's summary" on a client's page. The Edge Function `summary`:
1. checks the token, that the caller is this link's coach and that the tier is Pro or higher (else HTTP 402);
2. **counts the facts in code** (`facts.ts`, unit tested): sessions vs target, days left, level ups, personal bests, exercises with no progress for 3 sessions;
3. sends only those facts (numbers and exercise names, no names or emails) to **Gemini** (`gemini-3.5-flash-lite`) with a JSON `responseSchema`, so the answer always has the same fields (headline, sessions, wins, stalled, missed, focus);
4. saves it in `summaries/` and pushes "AI summary ready" to the coach.

Why this design: the model never does maths and can't invent numbers; the key stays on the server; the app gets clean fields to display, in the language the app shows (Arabic in Modern Standard Arabic). The focus is for the rest of this week while 2+ days are left, else for next week, and the card says which week it covers and when it was written.

## 7. Device features and local storage

Camera/gallery (`image_picker`) for profile, progress and exercise photos, and exercise clips (max 1 minute, checked again for 50 MB); **QR** code invite (`qr_flutter`) and scan (`mobile_scanner`); **microphone** voice notes (`record`, `audioplayers`); **file picker** for assessment PDFs; **vibration** when the rest timer ends. SharedPreferences stores theme, language, the cached exercise library and research list, and the once-per-account intro/tour flags. Firestore's offline cache lets a coach keep logging sets without signal.

## 8. Key decisions

| Decision | Why |
|---|---|
| Firebase Spark + Supabase free instead of Blaze | Blaze needs a credit card. The brief allows "any other storage backend"; Supabase Storage and Edge Functions cover files and server code. |
| Link id = `coachId_clientId`, workouts nested under the link | One link per pair, and the rules check membership from the path with one lookup. |
| Tier limit as a batch + rules, not a transaction | A client may not read an unlinked coach's doc, but the rules can (`get`/`getAfter`). |
| In-gym clients never read the plan | Coaches fear a client with the full plan stops renewing (the main business risk). They still see each session live and receive single "workout day" cards. |
| No phone numbers; invite by QR or email | Privacy for both sides. |
| The AI writes, the server counts | Reliable numbers, no hallucinated stats, structured output. |
| Writes in a session aren't awaited by the UI | Logging works without signal; Firestore syncs later. |
| Session time is optional | A coach can send a day without a time, or just start a session when the client walks in; nothing has to be scheduled first. |
| In-gym nudge = a check-in card in the chat | An in-gym client has a real relationship with the coach, so "No workout for N days. Everything OK?" lands in the chat and the client can answer; a remote client gets a push. |
| Lapse = pause, never delete | Coaches keep their history; clients keep read-only access. |
| Live state inside the workout doc (`live`: next set, rest end) | The watcher's "Up next" and rest countdown come from the same document as the sets, so they never disagree and need no extra listener. |
| Saved workouts are copied, not linked | Editing one client's day never changes the saved one or other clients' plans, and clients never need to read the coach's library. |
| Arabic in Modern Standard Arabic; exercise and machine names stay English | Fusha reads correctly for every Arab client; gyms label machines in English, so that's what clients look for. Body parts, muscles and units are translated with a fixed map. |
| Coach's own "How to do it" steps per exercise | The library's steps are English only; a coach writes Arabic cues once per plan and can hide them. |
| Exercise edits stored apart from the library (`edits/{exerciseId}`) | A coach can rename an exercise, add a photo, steps or a video for their clients without touching the shared library or other coaches. Picture order: coach photo, else GIF, else YouTube thumbnail. |
| Chat Media shows pictures only | Voice notes make sense in the conversation they belong to; a grid of play buttons told the coach nothing. The view reuses the chat's stream (`shareLatest` replays the last value), so it opens instantly and an empty chat says so instead of loading forever. |
| Side bar only when sideways | An upright tablet is tall and narrow enough for a bottom bar; a side bar there wasted width and squeezed the client tabs. |
| Release build with a `DEMO_TOOLS` flag | Debug builds are slow on emulators. The compile-time flag keeps the demo helpers (load demo data, test push) in the demo build and removes them from a real-phone build. |

## 9. Testing

- **104 Dart tests** (`flutter test`): session rules (level up, suggested day, last time, 24 h lock, live "up next", best set and volume), the inline number cell, saved-day copies and warm-up/cool-down round trips, week maths, progress, redirect guards, plan editor, assessment comparison and number parsing, tier prices, PubMed parsing, day-only session times, and widget tests for loading/empty/error states, Arabic RTL, dark mode, the responsive shell (rotation keeps state; bottom bar upright and side bar sideways on a tablet; no overflow at 320 dp with 130 % text).
- **62 security-rules tests** (Firestore emulator), allowed and denied cases.
- **Deno tests** for the AI fact counting.
- Manual two-account runs on Android emulators for every step (live session, chat, push, invites).

## 10. Limits and next steps

No real payments: prices are set, paying is not (the tier is a field). The exercise GIFs come from an open dataset whose licence must be confirmed before launch. Later: AI plan draft from a prompt, data export for coaches, an iOS build (needs a Mac and an Apple developer account for push).
