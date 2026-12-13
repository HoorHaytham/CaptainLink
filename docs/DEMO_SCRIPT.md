# Demo script (Dec 15)

Two Android emulators side by side (both with Google Play):
- **Left = Pixel_4 = coach** (`coach1@test.com`, Pro).
- **Right = Pixel_4_2 = client.** Starts signed out; a new client signs up live.

Target: about 12 minutes. "Say" lines are short on purpose: say them in your own words.

## 30 minutes before

- [ ] Close Docker / WSL and other heavy apps (the emulators need the RAM).
- [ ] Cold-boot both emulators. If "System UI isn't responding" pops up, tap **Wait**.
- [ ] Run the app on both (`flutter run -d emulator-5554`, then `-d emulator-5556`), or install the same build on both.
- [ ] Coach: signed in, English, light theme, Clients tab. Client emulator: signed out, on the login screen.
- [ ] Pick a **new email** for the live sign-up (an email can sign up only once), e.g. `sara.demo2@test.com`. Have a photo in the client emulator's gallery or use the emulator camera.
- [ ] Coach Profile → "Send me a test notification (debug)": the push must arrive. If not, check the internet and Google Play services.
- [ ] Backup: Client one (in-gym) already has a plan, history, a package and assessments. If a live step fails, continue the story with Client one.

## 1. The idea (1 min, coach screen)

Say: "In Egypt clients call their trainer Captain. Coaches track clients in notebooks or WhatsApp spreadsheets: clients never see their progress, and packages are counted by hand. CaptainLink connects them live. Coaches pay a monthly tier (Free 3 clients, Pro 15, Studio 40); clients are free. If a coach stops paying, extra clients are paused, never deleted."

Show: client list with weekly rings, filters, Profile → Subscription (tiers).

## 2. Invite → sign up (2 min)

1. Coach: **Add client** → In-gym → choose **Email** → type the new email.
   Say: "The invite only asks what's needed to start. Sessions per week and week start are set later on the client's page."
   (The other choice, **QR code**, shows a QR: "On real phones the client scans this; emulator cameras can't scan another screen.")
2. Client: **New here? Create an account** → name "Sara", role **Client**, profile photo from **camera** → sign up.
   Say: "Firebase Auth; the role is fixed at sign-up by the security rules; the photo goes to Supabase Storage."
3. Client Home shows the invite → **Accept**.
4. Coach: Sara appears in the list **by herself** (StreamProvider), "3 of 15 clients".
   Say: "Accepting is one batch: create the link, close the invite, coach counter +1. The rules refuse it if the coach is full."

## 3. Plan + package (2 min, coach)

0. Sara's page → tap **Sessions per week** → keep 3 (or change it); Week starts on → Saturday.
1. Sara → **Plan** tab → **Build a plan**: day "Push", add 2 exercises from the library (search "bench"), one rep range 8–12, Save → "version 1".
   Say: "The library comes from the ExerciseDB REST API, cached in SharedPreferences."
2. **Package** tab → New package → 10 sessions.
3. Client: Home shows the package → **Confirm**.

## 4. Session time + push (1 min)

1. Coach: **chat** icon → **Set session time** → today, in 5 minutes.
2. Client: push arrives → **tap it** → opens the chat → **Confirm**.
   Say: "The app calls our Supabase Edge Function, which checks the Firebase token and sends FCM. Tapping opens the right screen, even when the app was closed."
3. Coach: the card says Confirmed; the client row shows the time.

## 5. Live session (3 min), the core

1. Coach: Sara → **Start session** on the suggested day (Push).
2. Client: open the live session (Home → today's session).
3. Coach: tick sets. On the rep-range exercise log **12 reps** (top of the range).
   Client sees each set appear **live**, with the **level-up ↑** tag.
   Say: "StreamProvider over one workout document. Level up = any set at the top of the rep range → suggest more weight next time."
4. Rest timer: +15 s, Skip (it vibrates at zero).
5. Coach: **Finish session**.
   → the day ticks on both week strips, the package goes 10 → 9, and the client gets a push.
   Say: "Finish is one batch: finished time + package −1. Rules: only the logger can edit, for 24 hours."

## 6. Client side (1 min, client)

1. **Progress**: level-up card, personal bests.
2. Progress photos → add one (gallery) → **Send to coach**. Say: "Private by default; the coach can only read it while it's shared (rules + storage policies)."
3. Chat: record a short **voice note** (microphone).

## 7. Assessment + AI (2 min, coach)

1. Sara → **Assessments** → New assessment: weight, waist; attach a PDF (file picker) → Save.
2. **Overview** → AI card → **Write this week's summary**.
   Say: "Pro only. The server counts the facts in code (sessions vs target, level ups, stalled exercises) and Gemini only writes them up as fixed JSON fields. The API key lives in Supabase secrets, never in the app."
3. The coach gets "AI summary ready".

## 8. UI polish (1 min)

1. Profile → **Arabic**: the whole app flips right-to-left. **Dark** theme.
2. Rotate the coach emulator: the bottom bar moves to the side; the screen keeps its state.
3. Back to English / System.

## If something goes wrong

| Problem | Do |
|---|---|
| Push doesn't arrive | Say it's the emulator's Play services; show the in-app result instead (both screens update live anyway). |
| Live sign-up fails | Sign in on the client emulator as **Client one** and continue from step 4. |
| App frozen / ANR | Tap Wait; if needed restart the app (the session survives, Firebase keeps the login). |
| AI error | Show the summary saved in an earlier rehearsal (it stays in Firestore). |

## Where each grade is shown

| Criterion | Weight | Shown in |
|---|---|---|
| Idea, usefulness, monetization | 10% | 1 |
| UI/UX and responsiveness | 15% | 3, 8 (dark, Arabic RTL, rotation), empty/error states |
| Auth, backend, database | 15% | 2 (sign-up, role, photo), rules mentioned in 2, 5, 6 |
| Provider, StreamProvider, navigation | 15% | 2 (list updates), 5 (live session), push opening a screen |
| AI integration | 15% | 7 |
| User interactions + push | 15% | 2–6 (two accounts, live), 4 and 5 pushes |
| Media, device, local storage | 10% | camera (2), QR (2), microphone (6), file picker (7), vibration (5), SharedPreferences (3) |
| Code quality, testing, presentation | 5% | Mention: 62 Dart tests, 46 rules tests, `dart analyze` clean |
