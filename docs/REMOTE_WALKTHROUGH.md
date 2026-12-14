# Remote client walkthrough

An **online (remote) client** trains alone: they get the **full plan**, start and log their own workouts, and the coach follows along live and checks in through chat and the AI summary. No calls, no spreadsheets.

Recorded Dec 14, 2026 on two emulators: coach **Hoor** (Pro) on the tablet, client **Ahmed** (new account) on the phone. Every screenshot is from the real app; files are in [screenshots/remote](screenshots/remote).

| | In-gym client | **Remote client** |
|---|---|---|
| Sees the plan | No (sessions only) | **Yes, every day and exercise** |
| Who logs the workout | The coach, in the gym | **The client, on their own** |
| Coach sees the session | They are logging it | **Live, through Watch** |
| Session pack, session time | Yes | Not used |

---

## 1. The coach invites the client by email

**Coach:** Clients → **Add client** → Client type **Remote** ("They get the full plan and log workouts alone") → How to invite **Email** → type the client's email → **Create invite**.

<img src="screenshots/remote/01_coach_invite.png" width="420">

The invite waits under **Pending invites · Waiting · Remote**. No email is actually sent and no phone numbers are exchanged: the invite is a Firestore document with that email on it.

<img src="screenshots/remote/02_coach_pending.png" width="420">

> Say: "Remote is chosen here, on the invite. It's copied to the link when the client accepts, and it decides what the client may read."

## 2. The client signs up and accepts

**Client:** create an account with **that same email**, role **Client**. If they open the app before the coach has invited them, Home shows a **Join your coach** card: *wait for an invite, it shows up right here*, or scan the coach's QR code, or type a short code.

Because Home runs a live query on the client's email, the coach's invite appears on its own as **Hoor invited you · Remote → Accept**. After accepting, Home says **"Your plan is on its way"** and **"Hoor is preparing your plan"**.

<img src="screenshots/remote/03_client_plan_coming.png" width="300">

**Coach:** Ahmed appears in the list by himself (StreamProvider), "2 of 15 clients". The **Needs you** card now says **"Ahmed has no plan yet → Build plan"**.

<img src="screenshots/remote/04_coach_needs_you.png" width="420">

> Say: "Accepting is one batch: create the link, close the invite, coach counter +1. The security rules refuse it if the coach's tier is full."

## 3. The coach builds the plan

**Coach:** **Build plan** (from Needs you) → **Add day** → *From my workouts* → Push, then Pull. Saved workouts are **copies**: editing Ahmed's day never changes the saved one or another client's plan. Exercises can also come from the library (here: **Cable Crossover**, with its GIF and steps).

<img src="screenshots/remote/05_coach_add_day.png" width="420">

**Save** → the Plan tab says *Updated today*, and sessions per week follow the number of days (now **2**).

<img src="screenshots/remote/06_coach_plan_saved.png" width="420">

## 4. The client sees the full plan

**Client:** Home changes live to **"Today's workout is ready"**, with a **Start session** button, the suggested day (Push) and its exercise tiles.

<img src="screenshots/remote/07_client_home_plan.png" width="300">

The **Plan** tab shows every day, with sets × reps, weight and rest. This is what an in-gym client can't open: the rules block `plans` for in-gym links.

<img src="screenshots/remote/08_client_full_plan.png" width="300">

Tapping a library exercise opens the GIF, body part, target muscles, equipment and **How to do it** (or the coach's own steps, if they wrote any).

<img src="screenshots/remote/09_client_exercise.png" width="300">

> Say: "For remote clients the plan is the product. For in-gym clients it stays hidden, because coaches fear a client with the full plan stops renewing."

## 5. The client logs their own workout

**Client:** Home → **Start session**. The table works like the coach's: Set | kg | Reps | ✓.
- Ahmed logs **42.5 kg × 12** on Bench Press (8–12 range): 12 is the top of the range, so a lime **level-up arrow** appears and the next session suggests a heavier weight.
- A new weight **carries down** to the sets below.
- The **rest timer** starts (+15 s, Skip) and vibrates at zero.

<img src="screenshots/remote/10_client_logging.png" width="300">

## 6. The coach watches live

**Coach:** Ahmed's page shows **Live now: Push · 1 set → Watch**.

<img src="screenshots/remote/11_coach_live_card.png" width="420">

The watch screen follows every tick on Ahmed's phone: sets done, **Up next**, the shared rest countdown, and each set with its **Level up** tag.

<img src="screenshots/remote/12_coach_watching.png" width="420">

> Say: "One workout document; both phones listen to it with a StreamProvider. The 'up next' and rest end are stored in the same document, so the two screens never disagree."

## 7. The client finishes, and the coach gets a push

**Client:** **Finish session** → "Today ticks on the week calendar for both of you" → summary: *4 sets · 1 min · 3 level ups*.

<img src="screenshots/remote/13_client_finished.png" width="300">

**Coach:** the watch screen turns into the session summary (duration, sets, volume, best set per exercise), and the push **"Finished Push 💪"** arrives. Tapping a push opens the right screen, even from a closed app.

<img src="screenshots/remote/14_coach_finished_push.png" width="420">

**Client:** Home says *Great work today*, **Done today: Push**, the week ring is **1/2** with Monday ticked, and the next suggested day is **Pull**.

<img src="screenshots/remote/15_client_week_ticked.png" width="300">

> Say: "Only the person who logged a workout can edit it, for 24 hours. The rules check `loggedBy`, so the coach can't change a remote client's log."

## 8. Progress

**Client:** **Progress** → the level-up card and **personal bests** per exercise. Progress photos are private until the client sends one.

<img src="screenshots/remote/16_client_progress.png" width="300">

**Coach:** "Ahmed has no plan yet" has left Needs you by itself, and the row now reads **Remote · Last workout: today · 1/2**. A remote client with no workout in 7 days gets a one-tap **Nudge**.

<img src="screenshots/remote/17_coach_list_after.png" width="420">

## 9. Progress photos and chat

**Client:** Progress → **Add photo** → Camera or Gallery. Each photo shows its date and stays **private** (only the client sees it). Ahmed adds a *before* and an *after* photo, opens the after one → **Send to coach**.

<img src="screenshots/remote/21_client_send_photo.png" width="300">

The sent photo gets a lime ✈ mark; the before photo is still private.

<img src="screenshots/remote/22_client_photo_shared.png" width="300">

**Coach:** the chat gets a **📸 Progress photo · Mon, Dec 14** card, under the coach's earlier message. The chat also does pictures, voice notes, a "Send workout day" card and a Media view with every picture; each message pushes to the other phone.

<img src="screenshots/remote/23_coach_photo_card.png" width="420">

> Say: "The photo sits in a private Supabase bucket. Sending it copies the file into a folder the coach may read and sets `sharedWithCoach`; the rules only let the coach read shared photos. If Ahmed taps Stop sharing, the card says 'no longer shared'."

## 10. AI weekly summary (Pro)

**Coach:** Overview → **Write this week's summary**. The server counts the facts (sessions vs target, level-ups, personal bests, stalled exercises, how far behind pace), and Gemini only writes them up: a headline, the wins, one focus.

<img src="screenshots/remote/19_coach_ai_summary.png" width="420">

> Say: "Gemini never does the maths. Pace used to be left to the model, and it once called a client on track 'behind'. Now the server sends `behindPace` as a number and the model just phrases it. Only numbers and exercise names leave the app, never names, and the key lives in Supabase secrets."

---

## Demo order (remote focus, about 7 minutes)

| # | Phone | Do | Shows |
|---|---|---|---|
| 1 | Coach | Add client → Remote → Email | Invite, privacy (no phone numbers) |
| 2 | Client | Sign up with that email → Accept | Live invite query, Firebase Auth + role |
| 3 | Coach | Needs you → Build plan → From my workouts | Plan builder, saved-workout copies |
| 4 | Client | Home → Plan → open an exercise | Full plan, REST library with GIFs |
| 5 | Client | Start session, log a top-of-range set | Level up, carry-down, rest timer + vibration |
| 6 | Coach | Live now → Watch | StreamProvider, real time on two accounts |
| 7 | Client | Finish | Week tick on both, push to coach |
| 8 | Client | Progress | Personal bests |
| 9 | Client | Add photo → Send to coach | Gallery/camera, private by default, chat card |
| 10 | Coach | Chat, then AI summary | Chat, Gemini via Edge Function |
