# Learning log

One short entry per build step: what we built, the concepts, what to be able to explain in the demo.

## Step 0: Setup (Nov 28)
- `flutter create --org com.hoor --platforms android .` gives the package ID `com.hoor.captain_link`, which is how Firebase identifies the Android app.
- `flutterfire configure` registered that app in Firebase project `captain-link-c95e6` (owned by the harhor11 Google account) and generated `lib/firebase_options.dart` + `android/app/google-services.json`.
- `main()` is async: `WidgetsFlutterBinding.ensureInitialized()` must run before `Firebase.initializeApp()`, because plugins talk to native code before `runApp`.
- The Firebase API key in those files is a public project ID, not a secret; security comes from Firestore/Storage rules. Real secrets (Gemini key) stay in Cloud Functions.
- Firebase requires 2-Step Verification on the Google account; without it the API just returns 403.

## Step 1: App shell (Dec 3)
- Theme (`app/theme.dart`): wireframe colours for light/dark + a `ThemeExtension` for extra brand colours; 4 fonts bundled in `assets/fonts` so the app looks the same offline.
- Languages: text lives in `app_en.arb` / `app_ar.arb`; `flutter gen-l10n` makes `AppLocalizations`. Choosing Arabic flips the whole layout right-to-left automatically.
- Provider (L6): `MultiProvider` at the root; `SettingsProvider` is a `ChangeNotifier` → `notifyListeners()` rebuilds the app with the new theme/language. SharedPreferences (L5) saves the choice for next launch.
- go_router: `StatefulShellRoute` = bottom bar where each tab keeps its history. The guard `appRedirect` (role + location → allowed or redirect) runs before every navigation: signed out → login; on login while signed in → home; coach can't open /client pages and vice versa. Tested in `test/redirect_test.dart`.
- Sign-in is still a fake `DevSessionProvider`; step 2 swaps it for Firebase Auth.

## Step 2: Auth + profile photo (Dec 3)
- Backend choice: Firebase Spark (Auth, Firestore, FCM) + Supabase free (Storage, later Edge Functions), because Blaze needs a card. The brief allows "any other storage backend".
- Sign-up = `createUserWithEmailAndPassword`, then a `users/{uid}` doc with name + role (+ photoUrl). Firebase keeps the login on the phone, so the session survives restarts (persistent sessions).
- `SessionProvider` listens to two live streams: `authStateChanges` (who) → `users/{uid}` snapshots (role). `notifyListeners()` re-runs the router guard, which sends each role home; a splash screen shows while loading.
- Firestore rules: read/write only your own user doc; the role can't change after sign-up (a client can't make themselves a coach).
- Photo: `image_picker` (camera/gallery, shrunk to 512 px) → Supabase Storage `avatars/{uid}/avatar.jpg`. Supabase trusts the Firebase ID token (third-party auth); its SQL policies check the token's `iss`/`aud` and only allow the folder named after its `sub` (the uid).

## Step 3: Models, Firestore services, rules (Dec 7)
- Models (`lib/models/`) are plain classes with `fromMap`/`toMap`; services (`lib/services/`) are the only code that talks to Firestore, so screens never build queries.
- Data shape: `links/{coachId_clientId}` = one link per pair, and the id itself lets rules check membership; workouts live under the link (`links/{id}/workouts`) so the same check covers them.
- Accepting an invite is a **batch** (link + invite change together); saving a plan is a **transaction** (read version → write version + 1) so two saves can't share a number.
- Rules: invites only visible to the coach or the invited email; a client can create a link only from a matching open invite (`getAfter`); in-gym clients can't read plans; workouts only by the logger, editable < 24 h. 15 emulator tests (`test_rules/`) prove allowed + denied cases.
- Verified live with two accounts: coach invite → client accepts → coach seeds plan v1 + 3 workouts, all through the app (rules applied, no admin keys).

## Step 4: Invite + client list + client page (Dec 7)
- Coach home uses a **StreamProvider** over `links where coachId == me`: when a client accepts on their phone, the new row appears by itself.
- Invites: a bottom sheet (type, weekly target, week start), then a **QR** (`captainlink:invite:<id>`, scanned with mobile_scanner) or an **email** invite. No phone numbers anywhere.
- Tier limit: accept = one **batch** (link + invite + coach `activeClientCount +1`), and the **rules** reject it if the coach is at the limit (`get` before, `getAfter` after). Not a transaction, because a client may not read an unlinked coach's doc, but the rules can.
- Week maths: `(weekday - weekStart) % 7` gives the day in the week; "behind" = done < target × days passed / 7.
- Bugs fixed: sheet under the nav bar (`useRootNavigator`), QR in a dialog needs a fixed size (no intrinsic size), and a new link shows first from the local cache, so the client now waits for the server copy before reading the coach profile (otherwise the rules said "not linked" yet and killed that listener).

## Step 5: Exercise library (Dec 7)
- REST API (L6): `ExerciseApi` calls the free ExerciseDB API with `http.get`, checks the status code, and turns the JSON into `Exercise` objects with `fromJson`. No API key, so nothing secret in the app.
- Cache (L6 slides 72–76): `LibraryProvider` shows the saved list from SharedPreferences first, then fetches and saves the new one. No signal → the cached list stays and an "offline" note shows.
- Beyond the lecture: cursor paging (25 at a time, "load more" on scroll), a 400 ms search debounce, and a request number so a slow old answer can't overwrite a newer one.
- Custom exercises live in `library/{coachId}/exercises`, private to that coach (rules + 3 emulator tests). Tested live: add "Tire flip", delete it.
- GIFs: the grid shows still pictures (`TickerMode(enabled: false)` freezes the first frame); the GIF only plays when the exercise is opened. Missing GIFs on the server show an icon (`errorBuilder`).

## Step 6: Plan builder (Dec 8)
- `PlanEditor` is a **ChangeNotifier** (L4) that holds a working copy of the plan: days, selected day, `dirty`. Every edit goes through `_changed()`, which renumbers `order` and calls `notifyListeners()`. Save runs a Firestore **transaction** that bumps `version` (SPEC: changes apply from the next session).
- Models are immutable: edits make a new object with `copyWith`. `withType()` fills sensible defaults, and `toMap` saves only the fields of the chosen type (time → `seconds` only).
- UI (L2/L3): InputChips for days (long-press → ✕ / Add day), `ReorderableListView` with drag handles, big tappable values that open a −/+ bottom sheet (rep range keeps From ≤ To), and `PopScope` asks before swipe-back loses unsaved work.
- Bug fixed: "TextEditingController used after being disposed". `showDialog` returns when `pop` is called, but the dialog keeps rebuilding while it fades out. Fix: the dialog owns its controller in a StatefulWidget and disposes it in `dispose()` (shared `showTextPrompt`, also used for the profile name).
- Tested live: edit reps, superset, add day "Cardio", add Cable Crossover from the library, switch it to Time, bad YouTube link rejected, Save → version 2 in Firestore. 4 unit tests for the editor logic.

## Step 7: Live session (Dec 8)
- **StreamProvider (L6):** `SessionScreen` puts the live workout doc (`watchOne`) into the tree; widgets read it with `context.watch<Workout?>()`. Each ✓ updates the doc, so the other phone redraws once per set. Same screen for both sides: whoever logged it gets the table, everyone else watches (in-gym clients never need the plan, which the rules hide from them).
- Rules of the session are plain functions in `SessionLogic` (unit tested): level up = reps ≥ top of the rep range (rep-range only); suggested day = next after the last FINISHED workout, wrapping; "last time" = newest finished workout with that exercise; 24 h edit lock mirrors the rules. If any set leveled up last time, the kg pre-fills +2.5.
- Offline: the workout id is made on the phone (`doc()`), writes aren't awaited by the UI, so ticking works without signal (Firestore cache syncs later). Finish = one **batch**: `finishedAt` + package −1. Only finished workouts tick the week.
- `RestTimer` (ChangeNotifier) stores the END time, not seconds left (timers can fire late); +15 s, Skip, and `HapticFeedback.vibrate()` at zero (device capability).
- Tested live: Other day → Push, tick sets (level-up ↑, rest bar), restart → Resume, 42.5 kg suggestion, Finish → Tue ticked, 2/3, package 4 → 3, next = Pull. Watched a remote workout appear set by set (written from the Firebase console side). New rules test for open-sets → finish batch (23 pass), 37 Dart tests.

## Step 8: Client side (Dec 8)
- Home, Plan and Progress for the client. Plan: remote → coach's plan read-only (day tabs, GIF tiles); in-gym → lock note + session history (rules hide the plan). Progress: level-up card, per-exercise trend (`CustomPainter` sparkline), personal bests. All numbers come from pure functions in `Progress` (bests, trend, levelUps, weekStreak), unit tested.
- Firestore `snapshots()` is a **broadcast** stream: a widget that starts listening late gets nothing until the next change. `shareLatest()` (Stream.multi) replays the last value and keeps one Firestore listener. Fixed the step 7 History tab that spun forever.
- Progress photos: private Supabase bucket. Firestore rules decide who sees the photo LIST (client always, coach only while `sharedWithCoach` and the link is active); Storage policies decide who opens the FILE. "Send to coach" copies the file into `shared/{coach}/{client}/`, "Stop sharing" deletes the copy. Images load through 1-hour signed links. 3 new rules tests (26 pass).
- Tested live as Client one: tabs, upload from gallery, Send → Firestore `sharedWithCoach: true`, Stop sharing → false + copy removed, then sent again. Emulator froze (system_server ANR, PC low on RAM) → `adb reboot`.

## Step 9: Chat (Dec 8)
- One `ChatScreen` for both roles: `chats/{linkId}/messages` streamed newest-first into a reversed `ListView`. Types: text, image, voice, sessionTime, workoutDay. Paused link → read-only (rules + UI).
- Media goes to a private Supabase `chat` bucket at `{linkId}/{senderUid}/…`; the Storage policy splits the folder name on `_` to find both link members. Voice notes: `record` (AAC .m4a, microphone permission = device capability) and `audioplayers` playing a 1-hour signed URL. Long-press own media → delete file + doc for both.
- Coach cards: "Set session time" writes the message AND `link.nextSession` in one batch; the client's Confirm is a second batch. Rules: only the client, only `confirmed: false → true`, only on an active link. "Send workout day" copies the day's lines into the message (a snapshot), so in-gym clients see one shared day without reading `plans/`.
- Tested with two accounts on the emulator: text, voice record/play, photo, delete; coach saw it live, sent both cards; client list + client Home showed Thu 6:00 PM; client confirmed → "Confirmed". Fixed the full-screen composer sitting under the gesture bar (`MediaQuery.paddingOf`). 4 new rules tests (30 pass), 46 Dart tests.

## Step 10: Push notifications (Dec 9)
- No Blaze plan → no Firestore-triggered Cloud Function. Instead the app calls a **Supabase Edge Function** `push` right after it writes, with only `{linkId, kind, id}` (never the text). The function checks the caller's **Firebase ID token** (Google's public keys, `jose`), reads the real doc from Firestore with the service account, checks membership + active link + "your own, NEW event" (< 2 min, server-stamped), writes the text in the receiver's language and sends **FCM HTTP v1** to every phone in `users.fcmTokens`. Dead tokens (404) are removed. Secret = service account JSON in Supabase secrets, never in the app or git.
- Phone side (`NotificationService`, L8): ask permission (Android 13+), save the token with `arrayUnion` (+ `onTokenRefresh`), remove it on sign-out (two accounts on one phone). Three ways a push reaches the app: `onMessage` (app open → our own SnackBar, Android shows nothing), `onMessageOpenedApp` (background tap), `getInitialMessage` (closed-app tap, waits for the session before `router.go`). `data.route` picks the screen per receiver role.
- Pushes for: chat (text/photo/voice/cards), client confirms a session, workout finished, progress photo shared, coach Nudge (row button for clients quiet for 7 days). Hardening: confirm + share now store a server time (`confirmedAt`, `sharedAt`, rules force `request.time`), so an old event can't be re-pushed; ids with `/` are refused.
- Tested on the Play-Store emulators (Google Play services, which FCM needs): test push reached the tray for client and coach; app open → in-app banner, Open → Chat; app swiped away → tap cold-started it straight into Chat (`getInitialMessage`); sign-out emptied `fcmTokens`. 30 rules tests, 46 Dart tests. Not yet seen: a coach→client push on two phones at once (PC RAM); planned for demo prep.

## Step 11: AI weekly summary (Dec 10)
- Pro coaches tap "Write this week's summary" on the client page. The app calls the Supabase Edge Function `summary` with only `{linkId, week, weekStart}`. The function checks the Firebase token, that the caller is this link's coach, that the link is active and that the tier is Pro or higher (else **402**). The Gemini key lives only in Supabase secrets.
- **The server counts, the AI writes.** `facts.ts` works out the numbers in plain code (sessions vs target, days left, level ups, personal bests, exercises stalled for 3 sessions). Gemini only turns those facts into short text, forced into JSON by a `responseSchema` (headline, sessions, wins, stalled, missed, focus), so it can't invent numbers and the app gets clean fields. Privacy: no names or emails are sent, only numbers and exercise names.
- Saved to `summaries/{linkId}_{week}` with a server timestamp; the app shows it live with a StreamBuilder. Rules: only the coach can read it, and only the server can write it (rules tests: 31 pass). A repeat tap within 5 min reuses the saved one. The coach gets a push "AI summary ready". Shared Google helpers (token check, Firestore REST, FCM) moved into `_shared/google.ts` for both functions.
- Debugging lesson: the first try failed fast with a 500. Printing `FunctionException.details` showed Google had retired `gemini-2.5-flash` for new API keys, so we switched to `gemini-3.5-flash-lite` (the model can be overridden with the `GEMINI_MODEL` secret, no app update needed). Server errors now reach the phone only as "server error". Tested on the Pixel 4: the summary appeared with wins and a focus. Deno facts tests 3/3, Dart tests 46/46.

## Step 12: Assessments, packages, tiers + pause (Dec 11)
- **Assessments** live at `links/{linkId}/assessments/{id}` (nested like workouts, so the rules get membership from the path). There's a "Body basics" template (weight, body fat, muscle, waist, hips, chest, arm, thigh), custom results, a note, photos and an optional PDF/image report in the private Supabase bucket `assessments/{linkId}/{id}/…`, opened with a 1 h signed URL (`url_launcher` for a PDF, a dialog for an image). Each value shows "↓ −1.5 kg vs last": `changeSince` compares it with the nearest older assessment that has that metric. `parseNum` accepts "82,5" and Arabic digits.
- **The pause counter can't lie.** Pausing writes the link status and `activeClientCount ±1` (plus `countLink`) in one batch. The link rule uses `getAfter` to check that the counter changed by exactly 1, and the user rule uses `get`/`getAfter` on `countLink` to check that the link really flipped. Resume only works while under the tier limit. **Downgrade** = pause the extra clients first (the coach picks who stays), then change the tier, because the rules refuse a tier below the active count. This is SPEC's "paused, never cut off" rule.
- **Packages:** creating or changing one needs Pro (`isPaid` in the rules). `left − 1` at session finish is always allowed, and the client can only flip `confirmed`.
- Tested on the Pixel 4: package 12/12, two assessments with "vs last", PDF attached and opened, pause → count 1 → resume → count 2 (read back from Firestore). Rules tests 44/44, Dart tests 51/51.

## Step 13: Polish (Dec 11)
- **Loading, empty and error states** live in one file, `widgets/states.dart`. `snapshotState(snap, onRetry:)` returns a spinner, an error view with Retry, or `null` ("draw your data"). Retry listens again, because a Firestore listener is dead after an error. Before, a refused or failed stream left most screens spinning forever. The coach client list's `StreamProvider` had no `catchError`, so an error would have been *thrown* at the screen. Now each event is wrapped in Flutter's own `AsyncSnapshot`, so a provider and a StreamBuilder share one helper.
- **Responsive (L4):** `AdaptiveShell` uses a `LayoutBuilder` breakpoint. Under 600 dp the floating bar sits at the bottom; from 600 dp (landscape, tablet) the same bar stands on the start side (left in English, right in Arabic, because a `Row` follows the reading direction), and content is capped at 840 dp. The trap: if the tabs moved to a different place in the widget tree when the phone rotates, Flutter would rebuild them and lose all state (even a live session). So both layouts keep one tree, only the bars come and go, and the content has a `ValueKey`. Buttons that sat 88 dp up "above the bar" now ask `AdaptiveShell.barSpace(context)`.
- **Widget tests** (11 new, 62 in total): the Arabic error with Retry, the StreamProvider not throwing, dark colours, where the bar sits in portrait/landscape/Arabic, state surviving a rotation, and no overflow on a 320 dp phone with 130 % text. That last one found a real bug: the bar overflowed by 68 px. The fix: only the active pill is `Flexible` and its label gets "…".
- Checked on the Pixel 4 in landscape, dark and Arabic: no runtime errors. Open point: dates show Arabic-Indic digits (١٠) while counts show Western digits (15).

## Step 14: Rehearsal fixes (Dec 13)
- A full two-phone rehearsal gave 37 changes, built in groups A–I, each one analyzed, tested, installed on both phones and committed. The "Finish doesn't work" report was UX, not a bug: Finish saved every time, but the next screen invited a second Start. Now Finish shows a summary and the card says "Done today".
- **Live session:** the logger writes a small `live` map (next set, rest end) in the same update as the sets, so the client's "Up next", "5 of 12 sets" and rest countdown come from the one document both phones already watch. The inline number cell keeps its own value so a quick second tap isn't lost and Done + blur don't save twice (a widget test caught both).
- **Arabic:** every string rewritten in Modern Standard Arabic; units follow the language (كجم, ث); body parts and muscles from a fixed map, exercise and machine names stay English. Bidi lesson: an Arabic unit reads fine right to left on its own, only pure number formulas like "8–12" need an LTR isolate (`ltr()`).
- **New features:** coach's own "How to do it" steps per exercise; warm-up and cool-down per day; saved workouts that are **copied** into a plan (tests check a copy never changes the saved one). Library = one grid (own exercises first) + a Saved tab. The AI summary focuses on "this week" while 2+ days are left and writes in the app's language.
- Rules: photo chat card (client only, own photo) and `library/{coachId}/workouts` (coach only, checked shape). 85 Dart tests, 49 rules tests, analyze clean. Lesson the hard way: check a file name doesn't exist before writing a new file (I briefly overwrote `workout_service.dart` and restored it from git).
