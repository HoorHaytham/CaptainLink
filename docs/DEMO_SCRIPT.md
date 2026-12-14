# Demo script (Dec 15)

Two Android emulators side by side (both with Google Play):
- **Left = Pixel_4 = coach** (`coach1@test.com`, Pro).
- **Right = Pixel_4_-2 = client.** Starts signed out; a new client signs up live.

Target: about 12 minutes. "Say" lines are short on purpose: say them in your own words.

## 30 minutes before

- [ ] Close Docker / WSL, Android Studio and the **tablet emulator** (the two phones need the RAM).
- [ ] Cold-boot both emulators. If "System UI isn't responding" pops up, tap **Wait**.
- [ ] Install the same **release** build on both: much faster than debug on the emulators.
  `flutter build apk --release --dart-define=DEMO_TOOLS=true`, then `adb -s <device> install -r build/app/outputs/flutter-apk/app-release.apk`.
  `DEMO_TOOLS` keeps **Load demo data** and the test-notification button on Profile; a plain `--release` (for real phones) hides them.
- [ ] Supabase SQL Editor: [supabase/videos_bucket.sql](../supabase/videos_bucket.sql) has been run once (coach video uploads fail without it).
- [ ] **Wait for the client list before tapping** on the coach phone: the loading screen has a Log out button.
- [ ] Coach: signed in, English, light theme, Clients tab, a real-looking name and photo (not "test"). Client emulator: signed out, on the login screen.
- [ ] Pick a **new email** for the live sign-up (an email can sign up only once), e.g. `mona.demo@test.com`. Have a photo in the client emulator's gallery or use the emulator camera.
- [ ] Coach Library → **Saved** has a saved "Push" day and a warm-up set (so step 3 is quick). Make them in a rehearsal.
- [ ] Coach Profile → "Send me a test notification": the push must arrive. If not, check the internet and Google Play services.
- [ ] Backup: **Sara** (in-gym) already has a plan with a warm-up, history, a session pack, an assessment and an AI summary. If a live step fails, continue the story with Sara.

## 1. The idea (1 min, coach screen)

Say: "In Egypt clients call their trainer Captain. Coaches track clients in notebooks or WhatsApp spreadsheets: clients never see their progress, and packages are counted by hand. CaptainLink connects them live. Coaches pay monthly: Free (3 clients), Pro 299 EGP (15 clients, AI, assessments, packages), Studio 699 (40), Unlimited 1,199. That's about 20 pounds a client on Pro, less than one session. Clients are free. If a coach stops paying, extra clients are paused, never deleted."

Show: client list with weekly rings, filters, Profile → Subscription (the four tiers with prices).
(Optional opener: the 7-slide pitch in [docs/pitch/CaptainLink_pitch.pptx](pitch/CaptainLink_pitch.pptx), about 4:20 with its speaker notes. Then cut this step to the Subscription screen.)

## 2. Invite → sign up (2 min)

1. Coach: **Add client** → In-gym → **Email** → type the new email.
   Say: "The invite only asks what's needed to start. The rest is set later on the client's page."
   (The other choice, **QR code**, shows a QR: "On real phones the client scans this; emulator cameras can't scan another screen.")
2. Client: **New here? Create an account** → role **Client**, name, email, password → sign up. The intro pages show once → **Let's start**.
   The **guided tour** starts by itself: it dims the screen and lights up the real buttons one by one. Show 2 stops, then **Skip**.
   Say: "Firebase Auth; the role is fixed at sign-up by the security rules. The tour runs once; Profile offers 'Take the tour' only until it has been seen."
3. Client Home: the invite is already there, above the **Join your coach** card ("wait for an invite, or scan, or type a code") → **Accept**. Then Profile → photo from the **camera**.
   Say: "The invite query is live on my email, so it just appears. The photo goes to Supabase Storage." Home greets them with their photo: "Let's go, Mona!"
4. Coach: the new client appears in the list **by themself** (StreamProvider), "4 of 15 clients".
   Say: "Accepting is one batch: create the link, close the invite, coach counter +1. The rules refuse it if the coach is full."

## 3. Plan + session pack (2 min, coach)

1. Open the client: name with an **In-gym** pill; tap **This week** to show the settings (week start).
2. **Plan** tab → **Build a plan** → **Add day** → **From my workouts** → "Push".
   Say: "Saved workouts are copies: changing this client's day never changes the saved one or anyone else's plan."
3. Show the **Warm-up · dynamic** card at the top and **Cool-down · static** at the bottom; tap an exercise's **Reps** to show Range / Fixed / Time. Open ⋮ → details → **How to do it**: write one step in Arabic, keep "Show to client" on.
4. **Save** → back on the Plan tab, the day is highlighted, "Updated today". Sessions per week now follow the number of days.
   Say: "The library comes from the ExerciseDB REST API, cached in SharedPreferences. Your own exercises sit in the same grid."
   Optional (30 s): Library → open an exercise → **pencil** → the exercise editor: rename it (only for this coach), add a photo, steps, a YouTube link or a clip up to 1 min. "The public library never changes; these are the coach's own edits."
5. **Session pack** tab → New → 10 sessions. Client Home shows "10 of 10 sessions left" (no confirm step).

## 4. Session time + push (1 min)

1. Coach: **chat** icon → **Set session time** → today, in 5 minutes.
2. Client: push arrives → **tap it** → opens the chat → **Confirm**.
   Say: "The app calls our Supabase Edge Function, which checks the Firebase token and sends FCM. Tapping opens the right screen, even when the app was closed."
3. Coach: the card says Confirmed; the client row shows the time.

## 5. Live session (3 min), the core

1. Coach: client page → **Start session** on the suggested day (Push). The clock starts.
2. Client: Home → **Live now** → the session opens: warm-up list, "0 of N sets done", **Up next**.
3. Coach: tick sets; change kg once to show it **carries down** to the next sets. On the rep-range exercise log **12 reps** (top of the range).
   Client sees each set appear **live**, the shared **rest countdown**, Up next moving on, and a **level-up** banner with a buzz.
   Say: "One workout document; both phones listen to it. Level up = any set at the top of the rep range → suggest more weight next time."
4. Rest timer: +15 s, Skip (it vibrates at zero; the client's countdown follows).
5. Coach: **Finish session** → the summary dialog (sets, minutes, level ups, sessions left).
   → the day ticks on both week strips, the pack goes 10 → 9, the client gets a push, and the coach card says **Done today**.
   Say: "Finish is one batch: finished time + pack −1. Rules: only the logger can edit, for 24 hours."
6. History → open the session: duration, sets, volume, best set per exercise vs last time.

## 6. Client side (1 min, client)

1. **Progress**: level-up card, personal bests.
2. Progress photos (each shows its date) → add one → **Send to coach**. A "📸 Progress photo" card appears in the chat.
   Say: "Private by default; the coach can only see it while it's shared. Stop sharing and the card says 'no longer shared'."
3. Chat: record a short **voice note** (microphone); it stays in the chat. Open **Media** (top of the chat): every picture sent in this chat, in one grid (empty chats say so instead of loading).

## 7. Assessment + AI (2 min, coach)

1. Client → **Assessments** → New assessment: weight, waist; attach a PDF (file picker) → Save. The card is compact; tap it for the details page.
2. **Overview** → AI card → **Write this week's summary**.
   Say: "Pro only. The server counts the facts in code (sessions vs target, level ups, stalled exercises) and Gemini only writes them up as fixed JSON fields. It focuses on this week while days are left, and writes in the app's language. The API key lives in Supabase secrets, never in the app."
3. The card shows which week it covers and when it was written; the coach gets "AI summary ready".

## 8. UI polish (1 min)

1. Profile → **Arabic**: the whole app flips right-to-left, in Modern Standard Arabic. Library: body parts and muscles in Arabic (exercise and machine names stay English, like gyms label them). Units: كجم, ث. **Dark** theme.
2. Client in Arabic → plan → open the exercise: the coach's Arabic step from step 3.
3. Rotate the coach emulator: sideways, the bottom bar moves to the side; upright again, it comes back. The screen keeps its state.
   (On a tablet held upright the bar stays at the bottom and the client page's tabs spread across the full width.)
4. Back to English / System.

## If something goes wrong

| Problem | Do |
|---|---|
| Emulators slow | They run the release build; close the tablet emulator and Android Studio. |
| Push doesn't arrive | Say it's the emulator's Play services; show the in-app result instead (both screens update live anyway). |
| Live sign-up fails | Sign in on the client emulator as **Sara** and continue from step 4. |
| App frozen / ANR | Tap Wait; if needed restart the app (the session survives, Firebase keeps the login). |
| AI error | Show the summary saved in an earlier rehearsal (it stays in Firestore). |

## Where each grade is shown

| Criterion | Weight | Shown in |
|---|---|---|
| Idea, usefulness, monetization | 10% | 1 |
| UI/UX and responsiveness | 15% | 3, 5, 8 (dark, Arabic RTL, rotation), empty/error states |
| Auth, backend, database | 15% | 2 (sign-up, role, photo), rules mentioned in 2, 5, 6 |
| Provider, StreamProvider, navigation | 15% | 2 (list updates), 5 (live session), push opening a screen |
| AI integration | 15% | 7 |
| User interactions + push | 15% | 2–6 (two accounts, live), 4 and 5 pushes |
| Media, device, local storage | 10% | camera (2), QR (2), microphone (6), file picker (7), vibration (5), SharedPreferences (3) |
| Code quality, testing, presentation | 5% | Mention: 96 Dart tests, 56 rules tests, `dart analyze` clean |
