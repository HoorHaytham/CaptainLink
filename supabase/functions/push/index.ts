// Supabase Edge Function "push" (Deno + TypeScript).
//
// L8 sends pushes from a Firebase Cloud Function triggered by Firestore.
// That needs the paid Blaze plan, so here the APP calls this function
// right after it writes, with { linkId, kind, id }. We then:
//   1. check WHO is calling (their Firebase ID token, signed by Google),
//   2. read the link / message from Firestore and check they may do this,
//   3. write the text in the receiver's language + pick the screen to open,
//   4. send it with the FCM HTTP v1 API to every phone of the receiver.
//
// The Google helpers (token check, Firestore REST, FCM send) live in
// ../_shared/google.ts, shared with the `summary` function.

import {
  callerUid,
  getDoc,
  HttpError,
  isFresh,
  json,
  type Lang,
  send,
} from "../_shared/google.ts";

type Kind = "chat" | "finished" | "photo" | "nudge" | "test";

// ---------- 3. Texts (receiver's language) ---------------------------

const T = {
  en: {
    photo: "📷 Photo",
    voice: "🎤 Voice note",
    session: "New session time: tap to confirm",
    confirmed: "Confirmed the session ✓",
    day: (d: string) => `Workout: ${d}`,
    finished: (d: string) => `Finished ${d} 💪`,
    progressPhoto: "Sent you a progress photo",
    nudge: "Checking in: time for a workout? 💪",
    checkIn: (days?: number) =>
      days == null
        ? "Checking in 👋 Everything OK?"
        : `No workout for ${days} days. Everything OK? 👋`,
    testTitle: "CaptainLink",
    testBody: "Test notification: pushes work on this phone ✓",
  },
  ar: {
    photo: "📷 صورة",
    voice: "🎤 رسالة صوتية",
    session: "ميعاد تمرين جديد: دوس عشان تأكد",
    confirmed: "أكد الميعاد ✓",
    day: (d: string) => `تمرين: ${d}`,
    finished: (d: string) => `خلّص ${d} 💪`,
    progressPhoto: "بعتلك صورة تقدّم",
    nudge: "بطمّن عليك: إيه رأيك نتمرن؟ 💪",
    checkIn: (days?: number) =>
      days == null
        ? "بطمّن عليك 👋 كله تمام؟"
        : `بقالك ${days} يوم من غير تمرين. كله تمام؟ 👋`,
    testTitle: "CaptainLink",
    testBody: "إشعار تجربة: الإشعارات شغالة على الموبايل ده ✓",
  },
};

// ---------- The request -----------------------------------------------

Deno.serve(async (req) => {
  try {
    if (req.method !== "POST") throw new HttpError(405, "POST only");
    const me = await callerUid(req).catch(() => {
      throw new HttpError(401, "bad token");
    });
    const { linkId, kind, id } = await req.json() as {
      linkId: string;
      kind: Kind;
      id?: string;
    };
    // Plain ids only: a "/" would let a caller point us at another doc.
    const SAFE = /^[A-Za-z0-9_-]{1,200}$/;
    if (kind !== "test" && (!SAFE.test(linkId) || (id && !SAFE.test(id)))) {
      throw new HttpError(400, "bad id");
    }

    // Debug button: a push to MYSELF after 5 s (time to leave the app).
    if (kind === "test") {
      const self = await getDoc(`users/${me}`);
      if (!self) throw new HttpError(404, "no profile");
      const t = T[(self.lang as Lang) ?? "en"] ?? T.en;
      await new Promise((r) => setTimeout(r, 5000));
      // Opens the Chat tab (not Home), so a test can see the tap worked.
      const chatTab = self.role === "coach" ? "/coach/chat" : "/client/chat";
      const sent = await send({ ...self, uid: me }, t.testTitle, t.testBody, {
        route: chatTab,
        kind,
      });
      return json({ sent });
    }

    // Only the two people on an ACTIVE link (paused = read-only).
    const link = await getDoc(`links/${linkId}`);
    if (!link) throw new HttpError(404, "no link");
    if (me !== link.coachId && me !== link.clientId) {
      throw new HttpError(403, "not your link");
    }
    if (link.status !== "active") throw new HttpError(409, "link not active");

    const iAmCoach = me === link.coachId;
    const toUid: string = iAmCoach ? link.clientId : link.coachId;
    const [sender, receiver] = await Promise.all([
      getDoc(`users/${me}`),
      getDoc(`users/${toUid}`),
    ]);
    if (!receiver) throw new HttpError(404, "no receiver");
    const t = T[(receiver.lang as Lang) ?? "en"] ?? T.en;
    const title: string = sender?.name ?? "CaptainLink";

    // Which screen the tap opens, for the RECEIVER's role.
    const toCoach = !iAmCoach;
    const chatRoute = toCoach ? `/coach/chat/${linkId}` : "/client/chat";
    const clientPage = `/coach/clients/${linkId}`;

    let body: string;
    let route: string;

    if (kind === "chat") {
      const m = await getDoc(`chats/${linkId}/messages/${id}`);
      if (!m) throw new HttpError(404, "no message");
      const p = m.payload ?? {};
      if (m.type === "sessionTime" && p.confirmed && !iAmCoach) {
        // The client JUST confirmed the coach's card (server-stamped).
        if (!isFresh(p.confirmedAt)) throw new HttpError(409, "old confirm");
        body = t.confirmed;
      } else {
        // Your OWN, NEW message only (no re-sending old ones).
        if (m.senderId !== me) throw new HttpError(403, "not your message");
        if (!isFresh(m.createdAt)) throw new HttpError(409, "old message");
        body = m.type === "text"
          ? String(p.text ?? "").slice(0, 150)
          : m.type === "image"
          ? t.photo
          : m.type === "voice"
          ? t.voice
          : m.type === "sessionTime"
          ? t.session
          : m.type === "nudge"
          ? t.checkIn(typeof p.days === "number" ? p.days : undefined)
          : t.day(p.dayName ?? "");
      }
      route = chatRoute;
    } else if (kind === "finished") {
      const w = await getDoc(`links/${linkId}/workouts/${id}`);
      if (!w || w.loggedBy !== me) throw new HttpError(403, "not your workout");
      if (!isFresh(w.finishedAt)) throw new HttpError(409, "not just finished");
      body = t.finished(w.dayName ?? "");
      route = toCoach ? clientPage : "/client/home";
    } else if (kind === "photo") {
      const ph = await getDoc(`photos/${id}`);
      if (!ph || ph.clientId !== me || !ph.sharedWithCoach) {
        throw new HttpError(403, "not a shared photo of yours");
      }
      if (!isFresh(ph.sharedAt)) throw new HttpError(409, "not just shared");
      body = t.progressPhoto;
      route = clientPage;
    } else if (kind === "nudge") {
      if (!iAmCoach) throw new HttpError(403, "coach only");
      body = t.nudge;
      route = "/client/home";
    } else {
      throw new HttpError(400, "unknown kind");
    }

    const sent = await send({ ...receiver, uid: toUid }, title, body, {
      route,
      linkId,
      kind,
    });
    return json({ sent });
  } catch (e) {
    const status = e instanceof HttpError ? e.status : 500;
    if (status === 500) console.error(e);
    return json({ error: (e as Error).message }, status);
  }
});
