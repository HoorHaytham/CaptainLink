# CaptainLink — Build plan (Nov 28 → Dec 15, 2026)

How WE build it: one step per session, in this order. Each step = learn it, build it, run it, commit it.
Course requirements first; "nice to have" only if time is left. Tick boxes as we go.

## Rules for every step
1. Start: say what we're building, which lecture it uses, and what's beyond the lecture.
2. Build in small pieces; Hoor writes the `TODO(human)` parts.
3. Run on the emulator; fix errors together (explain the error, don't just patch it).
4. `dart analyze` clean → `git commit`.
5. End: 3–5 line summary of what Hoor should be able to explain in the demo. Append it to `docs/LEARNING_LOG.md`.

## Steps

| # | Step | Lectures | Target date | Done |
|---|---|---|---|---|
| 0 | Setup: flutter create, git, Firebase project (Blaze), flutterfire configure | L1, L8 | Nov 28 | [x] (no Blaze: Supabase covers Storage + functions, decided Dec 3) |
| 1 | App shell: folders, theme (light/dark, fonts), EN/AR localization + RTL, go_router with placeholder screens, Provider wiring | L1, L2, L4, L5, L6 | Nov 29 | [x] Dec 3 |
| 2 | Auth: sign up (role + profile photo from camera/gallery → Storage), log in, Google sign-in, log out, protected routes by role | L7, L8, L9 | Nov 30 | [x] Dec 3 (Google sign-in deferred: it is on the buffer cut list) |
| 3 | Models + Firestore services + first security rules; seed demo data | L6, L8 | Dec 1 | [x] Dec 7 (invites by QR or email decided Dec 3) |
| 4 | Coach: invite/link a client (tier limit transaction), client list, client page with tabs | L3, L5, L8 | Dec 2–3 | [x] Dec 7 (limit = batch + rules check instead of a transaction; QR scan + email invites) |
| 5 | Exercise library: REST API + JSON parsing + cache in SharedPreferences; custom exercises | L6, L7 | Dec 3 | [x] Dec 7 (ExerciseDB open API, 25 per page; GIFs only play when an exercise is opened) |
| 6 | Plan builder: days (name, add, delete), exercises (type, sets, reps, rest, superset), save with version | L2, L3, L6 | Dec 4–5 | [x] Dec 8 (exercises from the step 5 library picker; numbers via −/+ sheets) |
| 7 | **Live session (core workflow):** coach logs sets → client sees live (StreamProvider); rest timer; week ticking; level up; 24 h edit lock | L4, L6, L8 | Dec 6–7 | [x] Dec 8 (one SessionScreen for logger + watcher; finish = batch with package −1; vibration on rest end) |
| 8 | Client side: home, progress (level ups, bests), private progress photos + send to coach | L3, L9 | Dec 8 | [x] Dec 8 (private photos bucket + copy on share; shareLatest fix for late listeners) |
| 9 | Chat: text, images, voice notes (microphone), session-time card + confirm, send workout day | L8 | Dec 9 | [x] Dec 8 (private `chat` bucket per link; cards = batches with the link; only the newest session card can be confirmed) |
| 10 | Push notifications: FCM + Supabase Edge Function; tap opens the right screen | L8 | Dec 10 | [x] Dec 10 (no Blaze: app calls a Supabase Edge Function that verifies the Firebase ID token and sends FCM v1; server-stamped freshness against spam) |
| 11 | AI: Gemini weekly summary via Supabase Edge Function | L9 (hosted model idea) | Dec 11 | [x] Dec 10 (server counts the facts, Gemini only writes them up as schema JSON; Pro-gated with 402; model gemini-3.5-flash-lite) |
| 12 | Assessments, session packages, tiers + paused rule | L3, L8 | Dec 12 | [x] Dec 11 (assessments nested under the link + private `assessments` bucket; pause/resume and downgrade keep the client counter right via get/getAfter rules; package needs Pro) |
| 13 | Polish: dark mode + Arabic pass, responsiveness, empty/error states, a few widget tests | L4 | Dec 13 | [x] Dec 11 (shared loading/empty/error states with Retry; side nav bar from 600 dp that keeps tab state on rotation; 11 widget tests, one caught a nav-bar overflow) |
| 14 | Demo prep: two emulators/phones, seed accounts, demo script, final rules check | — | Dec 14 | [ ] |

Buffer: if a step slips, cut from the bottom of this list first: tiers UI → assessments file upload → Google sign-in → custom exercise videos. Never cut steps 2, 3, 7, 9, 10, 11 (graded requirements).

## Course requirement checklist (must be visible in the demo)
- [x] Firebase Auth with roles + profile image (step 2)
- [ ] Firestore + security rules (steps 3, 13) — rules + emulator tests done in step 3; final check in 13
- [x] Storage + a REST API (steps 2, 5)
- [x] Provider + StreamProvider (steps 1, 7)
- [x] Protected routes (step 2)
- [x] FCM; tap opens related screen (step 10)
- [x] One AI feature (step 11)
- [x] Camera/gallery + one more device capability: microphone, vibration (steps 2, 9, 7) — QR scanning (camera) added in step 4
- [x] Local storage: SharedPreferences (steps 1, 5)
- [ ] Persisted real-time two-account workflow (step 7)
- [ ] README: install, config, testing, no secrets (step 14)
- [ ] Short technical report: architecture, data model, APIs, AI, key decisions (step 14)

Source: `docs/project_description.pdf`. Note C: "Firebase Storage … **or any other storage backend**", so Supabase Storage is allowed. Auth must be Firebase Auth; push must use FCM.

Grading weights: idea/monetization 10%, UI/UX 15%, auth/backend/db 15%, Provider/navigation 15%, AI 15%, interaction/push 15%, media/device/local 10%, code quality/testing/presentation 5%.
