# CaptainLink — Product spec (agreed decisions)

Source of truth for WHAT we build. Everything here was decided with Hoor. Don't change it without asking.
Proposal doc: https://claude.ai/artifact/41aYi7Ahq9qeYfhXuVFPYD · Wireframes: https://claude.ai/artifact/ReN7fopjMQJ9UjEqeBD98H

## 1. The app in one paragraph
CaptainLink connects personal trainers ("Captain" is what Egyptian clients call their trainer) with their clients. The coach builds plans and logs sessions; the client sees plans, results and progress live. Arabic + English, light + dark.

## 2. Problem and audience
- **In-gym coaches** track clients in paper notebooks: easy to lose, hard to find last week's weights mid-session, no charts, clients never see their plan or progress, packages counted by hand.
- **Online coaches** (send a plan, track remotely, NO calls) use spreadsheets/CSV over WhatsApp: clumsy on a phone, a file per client and update, coach only sees the workout when the file comes back, no demos/reminders.
- Both fear that a client with the full plan stops renewing.

## 3. Roles and links
- Two roles chosen at sign-up: **Coach**, **Client**.
- **Inviting (decided Dec 3):** no phone numbers exchanged (privacy). Coach creates an invite (type only; **decided Dec 13:** weekly target and week start are not asked in the invite: they start at 3 and Saturday and the coach changes them later on the client page; **decided Dec 14:** for an in-gym client a Pro coach can set the session package in the invite, so it starts full before the first session; a package added later counts from then on) and either shows a **QR code** the client scans in the app (in-gym), or enters the client's **email** (remote) — the invite shows up for that email after sign-up/login. Accepting turns the invite into an active link. QR scanning also counts as a device capability.
- A coach–client **link** has: `type` = `inGym` (Sessions only — client can NOT read the plan) or `remote` (Full plan); `status` = pending | active | paused | ended; weekly target (e.g. 3); week start day; next session time; package (total, left — in-gym only).

## 4. Permissions
| Action | Coach | In-gym client | Remote client |
|---|---|---|---|
| Invite client, set link type and weekly target | yes | no | no |
| Create/edit plan | yes | no | no |
| View full plan | yes | no | yes |
| Log a workout | yes (coached sessions) | no | yes (own) |
| Edit a logged workout | logger only, within 24 h, marked "Edited" | no | logger only, within 24 h |
| View sessions and progress | linked clients only | own | own |
| Set next session time | yes | confirms | not used |
| Session package | creates/updates | views (no confirm step, decided Dec 13) | not used |
| Assessments | create/edit/upload | view own | view own |
| Progress photos | only photos the client sends | private by default; can send | same |
| Chat, voice notes | linked clients only | own coach | own coach |
| Delete own chat media | yes | yes | yes |
| AI weekly summary | Pro tier and above | no | no |
| Subscription | yes | no | no |
A paused link is read-only for both sides.

## 5. Features
**Coach**
- Client list: today's sessions, weekly progress ring per client, filters (all / in-gym / remote / behind), one-tap Nudge for clients with no workout in 7 days (**decided Dec 15:** for an in-gym client it is a check-in card in the chat, "No workout for 8 days. Everything OK?", so the client answers there; an online client gets a push for now, an automatic one later). A **Needs you** card on top lists what is left to do (a client with no plan → Build plan) and hides when nothing is left (**decided Dec 14**, replaces the Getting started checklist; **decided Dec 15:** no "Set time" row, a session time is optional). Rows show: in-gym → next session time; remote → last workout. (NOT the next workout name.)
- Client page: name with an In-gym/Remote pill (**decided Dec 13**, replaces the settings card; tap "This week" or ⚙ to change target and week start), next session card (suggested day = next in sequence, "Other day" to pick another, Change time; **decided Dec 15:** the coach can start a session any time, no day or time has to be set first), this week's calendar, package left, level ups, recent sessions, tabs Overview / Plan / History / Assessments / Package, Pro AI summary card, chat + settings icons.
- Plan builder: days named freely by the coach (Arabic or English) + automatic number; long-press day tabs → x to delete, + to add; day name shown big with an edit button (no "Arabic or English" label); exercises from GIF library or custom; type = **rep range | fixed reps | time**; sets, reps, rest, optional weight shown as large tappable values; superset link; coach video / YouTube / note; a collapsed "How to do it" per exercise: the coach can write their own steps (any language) and show or hide them for the client, else the library's English steps show (**decided Dec 13**). Changes apply from the next session; plan has a version number (kept internally; **decided Dec 13:** the coach sees "Updated today", and sessions per week follow the number of days).
- Warm-up (dynamic) and cool-down (static) per day, from library or custom stretches; shown on the client's plan and in the session, not logged as sets (**decided Dec 13**).
- My workouts: save a day or a stretch set ("Save to my workouts"); Add day → Blank or From my workouts (a copy, so editing it never changes the saved one or other clients); Library → Saved to view, rename, delete (**decided Dec 13**). The coach's own exercises sit inside the Library grid (first, with a small Custom tag), not in a separate tab.
- Exercise editor (**decided Dec 14**): New exercise and Edit (a pencil in the top corner of the exercise sheet) open the same editor: name, body part (pick or type your own), description, photo, steps, and a video as a link (YouTube or any link) and/or an uploaded clip (up to 1 min, 50 MB). The coach may also rename library exercises (overrides "names stay English" for their own copy; the public library never changes). Picture shown: the coach's photo, else the GIF, else the YouTube thumbnail. The client opens the video from the exercise sheet.
- Research tab (**decided Dec 15**): the newest exercise and health studies from PubMed (free REST API, no key), title + journal + date only, a tap opens the paper on PubMed; cached in SharedPreferences, pull to refresh. No AI summary.
- Coached session: table Set | Last time | kg | Reps | ✓, rest timer (+15 s, Skip), notes, up-next list, Finish session.
- Assessments: several per client, from a template OR an uploaded file; results compared with the previous one; add custom results; photos.
- Session packages (in-gym only: a remote client's page has no Session pack tab and the rules refuse one, **decided Dec 14**): sessions left; the client sees "X of Y sessions left" (**decided Dec 13:** no client confirm step).
**Client**
- Home: today's workout with GIF tiles, session time, weekly goal ring, streak, stats, recent sessions. With no coach yet, a **Join your coach** card: wait for an email invite (it appears by itself), or scan the QR, or type a code. A remote client whose coach hasn't saved a plan sees "<Coach> is preparing your plan" (**decided Dec 14**, replaces the Getting started checklist).
- Progress: level-up card, per-exercise trend, personal bests.
- Progress photos: private by default, each shows its date; "Send to coach" also posts a "📸 Progress photo · date" card in the chat (**decided Dec 13**), which shows "no longer shared" after Stop sharing.
**Shared**
- Chat: text, images, voice notes, "Set session time" card (client confirms; **decided Dec 15:** the time is optional, the coach can send a day only), "Send workout day" card, progress-photo card; a Media view with all pictures (**decided Dec 13**; voice notes removed from it Dec 14, they stay in the chat).
- Week tracking: a day ticks automatically when its session is logged (coach never ticks by hand); missed days show; resets on the week start day.
- **Level up:** when ANY set reaches the top of its rep range → suggest a heavier weight next time. Only for rep-range exercises. Fixed-rep and timed exercises track personal bests instead.
- Push notifications that open the related screen.
- Light/dark, Arabic RTL/English, Arabic in Fusha. Exercise names and machine names stay English; body parts, muscles and simple equipment show in Arabic (**decided Dec 13**).
**Removed on purpose:** client "request today's workout" (abuse risk). No in-app calls.

## 6. Main two-account workflow (must be demoed, persisted, real time)
1. Coach invites client (in-gym) → client signs up as Client. Coach sets the weekly target and week start on the client page when needed.
2. Coach builds plan + package.
3. Coach sends "Set session time" card → client gets push, taps it, confirms.
4. Coach starts suggested day, logs sets → client sees each set appear live (with level-up tag).
5. Finish → day ticks on both calendars, package −1, client gets a push.
6. Client sends a progress photo to coach.
7. Coach records an assessment; Pro: reads AI weekly summary.
Remote variant: client logs own workout; coach watches live.

## 7. Monetization (coaches pay; clients free)
| Tier | Active clients | Adds | Price EGP/mo |
|---|---|---|---|
| Free | 3 | plans, logging, chat, library | 0 |
| Pro | 15 | AI summaries, assessments, packages | 299 |
| Studio | 40 | everything in Pro | 699 |
| Unlimited | no limit | everything in Pro | 1,199 |
Lapse rule: **paused, never cut off** — coach picks who stays active within Free limit; others keep plan + history read-only. Client limit enforced by a Firestore transaction (accepting a client + incrementing the coach's active count together). No real payments in the course version: tier is a field.

## 8. AI
Gemini weekly client summary (Pro): input = week's workouts, plan, target as JSON → Supabase Edge Function (holds the API key) → Gemini → saved in `summaries`, push to coach. Content: sessions vs target, level ups/PBs, stalled exercises, missed days, one focus for next week.
Later (not this version): AI plan draft from a prompt.

## 9. Data (Firestore)
- `users/{uid}`: name, role, photoUrl, lang, tier, activeClientCount (coach), fcmTokens
- `invites/{id}`: coachId, coachName, type, weeklyTarget, weekStart, email?, status (open|accepted), createdAt — the QR contains the id
- `links/{coachId_clientId}` (id = coach uid + "_" + client uid, so one link per pair and rules can check membership): inviteId, coachId, clientId, status, type, weeklyTarget, weekStart, nextSession {at, confirmed, dayOnly?}, package {total, left, confirmed}, accessUntil?
- `plans/{linkId}`: version, days[{id, name, order, warmup[]?, cooldown[]?, exercises[{exerciseId|custom, name, type, sets, repMin, repMax, reps, seconds, weight?, restSec, supersetWithNext, videoUrl?, youtube?, note?, steps?, showSteps}]}]
- `library/{coachId}/exercises/{id}`: custom exercises: name, bodyPart (a library one or typed), note, createdAt
- `library/{coachId}/edits/{exerciseId}`: the coach's changes to any exercise: name?, photoUrl?, steps?, note?, youtube? (any video link), videoUrl? (Supabase bucket `videos`)
- `library/{coachId}/workouts/{id}`: saved workouts and stretch sets: name, kind (day|warmup|cooldown), exercises[], warmup[]?, cooldown[]?, createdAt (coach only)
- `links/{linkId}/workouts/{id}` (nested under the link so rules check membership from the path): dayId, dayName, date, loggedBy, sets[{exercise, weight, reps|seconds, levelUp}], notes, edited, createdAt
- `links/{linkId}/assessments/{id}` (nested like workouts, decided Dec 11): date, source (template|file), results{metric: value}, custom[{name, value, unit}], photoPaths, filePath, fileName, note. Template = weight, body fat %, muscle mass, waist, hips, chest, arm, thigh; files = PDF or image (Supabase bucket `assessments`)
- `photos/{id}`: clientId, url, sharedWithCoach, createdAt
- `chats/{linkId}/messages/{id}`: senderId, type (text|image|voice|sessionTime|workoutDay|photo|nudge), payload, createdAt
- `summaries/{linkId_week}`: text, createdAt
Storage (**Supabase Storage**; Firebase Storage needs Blaze): profile images, progress photos, chat images, voice notes, assessment files, coach videos.

## 10. Security rules (must have)
Own user doc only · coach reads only linked clients · in-gym clients can't read `plans` · remote clients read-only on plan · workout written only by `loggedBy`, editable < 24 h · chat readable only by the two link members; sender deletes own media · photos readable by coach only if `sharedWithCoach` · paused link read-only · tier limit via transaction · no API keys in the app.

## 11. Local storage
SharedPreferences: theme, language, default rest time, cached exercise library. Firestore offline persistence for logging without signal.

## 12. Design
Berry `#7A1042` (dark mode `#B8346F`), lime `#B5D043`, ink `#1B1118`, bg `#F6F5F4`, surfaces white with thin borders `#ECE8E6`, radius 16–20. Fonts: Syne (headings), Figtree (body), Cairo + IBM Plex Sans Arabic (Arabic). Floating dark bottom nav with lime active pill. No back buttons: swipe back from the left edge. Exercise GIF tiles. Subtle motion (cards rise in, rings fill). Follow the wireframes.

## 13. Open items
- ~~Prices for Pro/Studio/Unlimited~~ Decided Dec 14: 299 / 699 / 1,199 EGP a month, monthly only (about 20 EGP per client a month on Pro).
- Exercise GIF source: open exercises dataset for the demo (GIFs © Gym visual, licensing to confirm); a licensed source for launch.
- ~~Blaze plan~~ Decided Dec 3: **Firebase Spark** (Auth, Firestore, FCM delivery) + **Supabase free** (Storage, Edge Functions that send FCM pushes and call Gemini). No card. Brief §3C allows "any other storage backend"; Supabase trusts Firebase ID tokens (third-party auth).

## 14. Later list (not this version)
AI plan draft · coach data export · in-app calls/live group sessions · full-screen rest timer · celebration animations · swipe gestures on sets/clients · licensed GIFs · real payments (prices are set; paying is not) · trademark/app-store check.
