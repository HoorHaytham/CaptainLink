# CaptainLink: demo script (Dec 15)

About 10 minutes. **Phone A = coach** (Pixel_4), **Phone B = client** (second Play-Store emulator or a real phone). Every step is live and persisted; the "Shows" column is the course requirement being graded.

## Before the demo (the evening before + 15 min before)

- [ ] `flutter run` builds on both devices (debug build, so the debug buttons are there if needed).
- [ ] Phone A signed in as **coach1** (Pro). Profile name is a real-looking name, not "test".
- [ ] Phone B: signed **out** (we sign up a new client live). Have a fresh email ready, e.g. `client3@test.com`.
- [ ] Both phones: English, light mode, notifications allowed, volume on (voice note).
- [ ] A gallery photo on Phone B (progress photo) and on Phone A (assessment photo). `adb push` one if the emulator is empty.
- [ ] Coach has a plan template ready to copy (Client one's plan) so step 2 is quick.
- [ ] Close Android Studio's other emulators and heavy apps (RAM). If an emulator shows "System UI isn't responding", tap **Wait**.
- [ ] Wi-Fi on; open the Firebase console tab (Firestore) on the laptop to show data landing.

## Script

| # | Phone | Do | Say (short) | Shows |
|---|---|---|---|---|
| 1 | B | Sign up → role **Client** → photo from **camera** → Create | "Two roles chosen at sign-up; the photo goes to Supabase Storage." | Auth + roles, profile image, camera |
| 2 | A | Clients → **Add client** → In-gym, 3/week, Saturday → **Show QR** | "No phone numbers: the coach shows a QR." | |
| 3 | B | Home → **Scan QR** → Accept | "Accepting is one batch: link + invite + the coach's client counter. The rules refuse it if the coach is at the tier limit." | QR (device), Firestore rules |
| 4 | A | The new client appears by itself in the list | "That's a StreamProvider over my links: no refresh." | **StreamProvider**, real time |
| 5 | A | Open client → Plan → build 1 day (or copy) → Save. Package tab → **New package** 12 | "Plan saves in a transaction that bumps the version. Packages are a Pro feature." | |
| 6 | A | Chat → **Set session time** card | | |
| 7 | B | Push arrives → tap it → opens Chat → **Confirm** | "Push goes through our Supabase Edge Function, which checks the Firebase token and sends FCM v1. Tapping opens the right screen." | **FCM, tap opens screen** |
| 8 | A | Overview → **Start session** (suggested day) → log 2–3 sets, ✓, rest timer runs | | |
| 9 | B | Home shows the live session: each set appears as A ticks it, with **↑ level up** on the top of the rep range | "Same screen on both phones: one workout document, StreamProvider. Level up = any set hits the top of its rep range." | **Persisted real-time two-account workflow** |
| 10 | A | Rest timer ends → phone **vibrates**. **Finish session** | "Finish is one batch: finished + package minus one." | Vibration (device) |
| 11 | both | Week calendar ticks on both; package 12 → 11; B gets a push | | |
| 12 | B | Chat → hold mic → **voice note** → send; Progress → add photo from **gallery** → **Send to coach** | "Photos are private until the client sends one." | Microphone, gallery, Storage |
| 13 | A | Client page → Assessments → open the existing one: "↓ −1.5 kg vs last", **Open report** (PDF) | | |
| 14 | A | Overview → **Write this week's summary** | "The server counts the facts, Gemini only writes them up into a fixed JSON schema, so it can't invent numbers. The key never leaves Supabase." | **AI feature** |
| 15 | A | Profile → **Arabic** + **Dark**; rotate the phone | "Arabic flips to right-to-left by itself. In landscape the bar moves to the side and nothing reloads." | UI/UX, local storage (SharedPreferences remembers it) |
| 16 | A | Library tab: search "press", go offline → still there | "Open REST API, cached in SharedPreferences." | **REST API**, local storage |
| 17 | laptop | Show `firestore.rules` + run the rules tests | "Every rule is checked on the server and has a test that tries to break it." | Security rules, testing |

**Remote variant** (if time): log in as Client two on Phone B, start a workout there, watch it live on Phone A.

## If something goes wrong

- **Push late or missing:** say "FCM delivery can take a few seconds on emulators", open the chat by hand; the data is already there live.
- **AI summary error:** a repeat tap within 5 min reuses the saved one; the AI card from an earlier run is still on Client one's page.
- **Emulator frozen (RAM):** `adb -s <id> reboot`; the session is persisted, so it resumes where it stopped.
- **QR camera fails on the emulator:** use the **email invite** instead (Add client → Email), then sign in on Phone B with that email.

## Questions to be ready for

- *Why Supabase?* Firebase Storage and Cloud Functions need the Blaze plan (a card). The brief allows another storage backend; Supabase trusts the Firebase ID token, so there's still one login.
- *Why a batch and not a transaction for the tier limit?* The client can't read the coach's doc before being linked; the rules can, and compare the counter before/after the batch.
- *Where's the Gemini key?* Supabase secrets, read only by the Edge Function. The keys in the app are public identifiers.
- *How does the client see sets live?* `StreamProvider` over one workout document; each ✓ updates it; Firestore pushes the change to every listener.
- *What if the coach has no signal?* Firestore's offline cache: the workout id is made on the phone and writes sync later.
