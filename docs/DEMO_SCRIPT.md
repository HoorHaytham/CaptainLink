# Demo script (Dec 15): the remote client

The story: an **online coach** and a **remote client** who trains alone. The coach invites them, sends a plan, and follows every set live, without calls or spreadsheets. In-gym gets a 30-second contrast at the end.
Step-by-step screenshots of this exact flow: [REMOTE_WALKTHROUGH.md](REMOTE_WALKTHROUGH.md).

Two Android emulators side by side (both with Google Play):
- **Left = coach phone**, signed in as **Hoor** (`coach_hoor@gmail.com`, Pro).
- **Right = client phone.** Starts signed out; a new remote client signs up live.

Target: about 12 minutes. "Say" lines are short on purpose: say them in your own words.

## 30 minutes before

- [ ] Close Docker / WSL, Android Studio and the **tablet emulator** (the two phones need the RAM).
- [ ] Cold-boot both emulators. If "System UI isn't responding" pops up, tap **Wait**.
- [ ] Install the same **release** build on both: much faster than debug on the emulators.
  `flutter build apk --release --dart-define=DEMO_TOOLS=true`, then `adb -s <device> install -r build/app/outputs/flutter-apk/app-release.apk`.
  `DEMO_TOOLS` keeps **Load demo data** and the test-notification button on Profile; a plain `--release` (for real phones) hides them.
- [ ] Supabase SQL Editor: [supabase/videos_bucket.sql](../supabase/videos_bucket.sql) has been run once (coach video uploads fail without it).
- [ ] Coach phone: signed in as Hoor, English, light theme, Clients tab. Give Hoor a **profile photo** and a capitalised name ("Hoor") on Profile first. **Wait for the client list before tapping**: the loading screen has a Log out button.
- [ ] Client phone: signed out, on the login screen.
- [ ] Pick a **new email** for the live sign-up (an email can sign up only once), e.g. `omar.demo@test.com`.
- [ ] Put a progress photo in the client phone's gallery: `adb -s <client> push before.png /sdcard/Pictures/`. Gallery needs no permission. If you use the camera instead, Android asks once: tap **While using the app**.
- [ ] Hoor's Library → **Saved** has **Push** and **Pull** (they are there from the Dec 14 rehearsal).
- [ ] Coach Profile → "Send me a test notification": the push must arrive. If not, check the internet and Google Play services.
- [ ] Backups, both linked to Hoor:
  - **Ahmed** (`ahmed@gmail.com`, remote): has a plan, a finished Push session with level ups, two progress photos, a chat and an AI summary.
  - **Malak** (`malak@gmail.com`, in-gym): has a plan, history and an AI summary.

## 1. The idea (1 min, coach phone)

Say: "In Egypt clients call their trainer Captain. Online coaches send plans as spreadsheets over WhatsApp: a file per client, and they only see the workout when the file comes back. CaptainLink gives the remote client the full plan on their phone, and the coach watches each set live. Coaches pay monthly: Free (3 clients), Pro 299 EGP (15 clients, AI, assessments, packages), Studio 699, Unlimited 1,199. That's about 20 pounds a client on Pro. Clients are free, and if a coach stops paying, extra clients are paused, never deleted."

Show: the client list, the **Remote** filter, Profile → Subscription (the four tiers).
(Optional opener: the 7-slide pitch in [pitch/CaptainLink_pitch.pptx](pitch/CaptainLink_pitch.pptx), about 4:20 with its speaker notes. Then cut this step to the Subscription screen.)

## 2. Invite a remote client (2 min)

1. Coach: **Add client** → **Remote** ("They get the full plan and log workouts alone") → **Email** → the new email → **Create invite**. It waits under **Pending invites · Waiting · Remote**.
   Say: "No phone numbers are exchanged. In the gym I'd show this as a QR code instead." (Tap **QR code** once to show it, then back to Email.)
2. Client: **New here? Create an account** → role **Client**, name, that email, password. Intro pages → **Let's start**.
   The **guided tour** starts: show 2 stops (one is "Join your coach: your coach can invite your email…"), then **Skip**.
   Say: "Firebase Auth; the role is fixed at sign-up by the security rules."
3. Client Home: the invite is already there, above the **Join your coach** card (wait for an invite, or scan, or type a code) → **Accept** → **Accept**.
   Say: "Home runs a live query on my email, so the invite just appears."
4. Both phones change by themselves:
   - Client: **"Your plan is on its way"** and **"Hoor is preparing your plan"**.
   - Coach: the client appears in the list (StreamProvider), "3 of 15 clients", and **Needs you** says **"Omar has no plan yet → Build plan"**.
   Say: "Accepting is one batch: create the link, close the invite, coach counter +1. The rules refuse it if the coach's tier is full."

## 3. Send the plan (1.5 min, coach)

1. **Needs you → Build plan** → **Add day** → **From my workouts** → Push. Long-press the day tab → **+** → From my workouts → Pull.
   Say: "Saved workouts are copies: editing Omar's day never changes the saved one or anyone else's plan."
2. On Push: **Add exercise** → pick a library exercise with a GIF (e.g. **Cable Crossover**) → **Add to day**. Tap its **Reps** to show Range / Fixed / Time. Open ⋮ → **How to do it**: write one step in Arabic, keep "Show to client" on.
   Say: "The library is the ExerciseDB REST API, cached in SharedPreferences."
3. **Save** → "Updated today", and sessions per week become **2** (one per day). "Omar has no plan yet" leaves Needs you by itself.
   Optional (30 s): Library → open an exercise → **pencil** → the exercise editor (rename for this coach only, photo, steps, YouTube link or a 1-minute clip).

## 4. The client opens the full plan (1 min, client)

1. Home has already changed: **Today's workout is ready · Push**, the exercise tiles, **Start session**.
2. **Plan** tab: every day, sets × reps, weight, rest. Tap the library exercise: GIF, muscles, equipment, and the coach's Arabic step.
   Say: "This is the difference between the two link types. A remote client reads the plan; for an in-gym client the rules block the `plans` document, because coaches fear a client with the full plan stops renewing."

## 5. The client trains, the coach watches (3 min), the core

1. Client: Home → **Start session**. The clock starts; **Up next** shows the first set.
2. Client: on the rep-range exercise set the kg once (it **carries down** to the sets below) and log **12 reps** (top of 8–12) → ✓. The lime **level-up arrow** appears; the **rest timer** starts (+15 s, Skip; it vibrates at zero).
3. Coach: the client's row / page shows **Live now: Push → Watch**. Tick 2–3 more sets on the client: each one appears on the coach phone **live**, with **Level up** tags, the same rest countdown and Up next.
   Say: "One workout document; both phones listen to it with a StreamProvider. Up next and the rest end are stored in that same document, so the screens never disagree."
4. Client: **Finish session** → "Today ticks on the week calendar for both of you" → summary (sets, minutes, level ups).
5. Coach: the push **"Finished Push 💪"** arrives → **Open** → the session summary: duration, volume, best set per exercise.
   Say: "The app calls our Supabase Edge Function, which checks the Firebase token and sends FCM. Tapping opens the right screen, even from a closed app. Only the person who logged a workout can edit it, for 24 hours, so a coach can't change a remote client's log."
6. Client Home: **Done today: Push**, week ring **1/2** with today ticked, next suggested day **Pull**. Coach row: **Last workout: today · 1/2**.

## 6. Progress, photos, chat (1.5 min, client then coach)

1. Client: **Progress** → level-up card, personal bests.
2. **Add photo** → **Gallery** → the photo (it shows its date, private) → tap it → **Send to coach**. It gets a lime ✈ mark.
   Say: "Private by default. Sending copies the file to a folder the coach may read; the rules only show the coach shared photos. Stop sharing and the chat card says 'no longer shared'."
3. Coach: chat → the **📸 Progress photo** card. Reply with a **voice note** (microphone); the client gets a push. Open **Media** (top of the chat): every picture in one grid.

## 7. Check-in: assessment + AI (2 min, coach)

1. Client page → **Assessments** → New assessment: weight, waist; attach a PDF (file picker) → Save. The client can view it.
2. **Overview** → AI card → **Write this week's summary**.
   Say: "Pro only. The server counts the facts in code: sessions vs target, level ups, personal bests, stalled exercises, and how far behind pace. Gemini only writes them up as fixed JSON fields. In rehearsal it once called an on-track client 'behind', so pace is now a number the server sends. Only numbers and exercise names leave the app, never names, and the key lives in Supabase secrets."
3. The card shows which week it covers and when it was written; the coach gets "AI summary ready".
4. Clients list: point at **Nudge**: a remote client with no workout in 7 days gets a one-tap push.

## 8. In-gym in 30 seconds (coach)

Open **Malak** (In-gym): the coach logs her sessions in the gym, she watches live and never sees the plan. The **Session pack** tab ("X of Y sessions left", −1 per finished session; create one in rehearsal if she has none) and **Set session time** in chat (she confirms) only exist for in-gym. Needs you says **"Malak has no session time → Set time"**.

## 9. UI polish (1 min)

1. Profile → **Arabic**: the whole app flips right-to-left, in Modern Standard Arabic. Body parts and muscles in Arabic; exercise and machine names stay English, like gyms label them. Units: كجم, ث. **Dark** theme.
2. Client in Arabic → plan → the coach's Arabic step from step 3.
3. Rotate the coach phone: sideways, the bottom bar moves to the side; upright, it comes back. The screen keeps its state.
4. Back to English / System.

## If something goes wrong

| Problem | Do |
|---|---|
| Emulators slow | They run the release build; close the tablet emulator and Android Studio. |
| Push doesn't arrive | Say it's the emulator's Play services; show the result in the app instead (both screens update live anyway). |
| Live sign-up fails | Sign in on the client phone as **Ahmed** (remote, already linked) and continue from step 4. |
| App frozen / ANR | Tap Wait; if needed restart the app (the session survives, Firebase keeps the login). |
| AI error | Show Ahmed's saved summary (it stays in Firestore). |
| Camera permission prompt | Tap **While using the app**, or use Gallery (no permission needed). |

## Where each grade is shown

| Criterion | Weight | Shown in |
|---|---|---|
| Idea, usefulness, monetization | 10% | 1, 8 |
| UI/UX and responsiveness | 15% | 2 (tour), 3, 5, 9 (dark, Arabic RTL, rotation), empty/waiting states (2) |
| Auth, backend, database | 15% | 2 (sign-up, role, accept batch), rules in 4 (plan), 5 (24 h edit), 6 (photos) |
| Provider, StreamProvider, navigation | 15% | 2 (list + Needs you update), 5 (live session), push opening a screen (5) |
| AI integration | 15% | 7 |
| User interactions + push | 15% | 2–6 (two accounts, live), pushes in 5 and 6 |
| Media, device, local storage | 10% | gallery/camera (6), QR (2), microphone (6), file picker (7), vibration (5), SharedPreferences (3) |
| Code quality, testing, presentation | 5% | Mention: 98 Dart tests, 56 rules tests, 4 Deno tests, `dart analyze` clean |
