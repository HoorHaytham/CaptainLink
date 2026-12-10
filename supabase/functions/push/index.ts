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
// Secret (Supabase → Edge Functions → Secrets, never in git):
//   FCM_SERVICE_ACCOUNT = the Firebase service account JSON.
// It lets us act as the server: read Firestore (rules don't apply to it,
// so every permission check below matters) and send through FCM.

import {
  createRemoteJWKSet,
  importPKCS8,
  jwtVerify,
  SignJWT,
} from "npm:jose@5.9.6";

const PROJECT = "captain-link-c95e6";
const DB =
  `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const FRESH_MS = 2 * 60 * 1000; // a chat/finish push only for NEW events

type Kind = "chat" | "finished" | "photo" | "nudge" | "test";
type Lang = "en" | "ar";
type Doc = Record<string, any>;

// ---------- 1. Who is calling? ----------------------------------------

// Google's public keys for Firebase ID tokens (cached by jose).
const firebaseKeys = createRemoteJWKSet(
  new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com",
  ),
);

async function callerUid(req: Request): Promise<string> {
  const token = (req.headers.get("Authorization") ?? "").replace(
    /^Bearer /,
    "",
  );
  // Signature + "issued by OUR Firebase project, for our project".
  const { payload } = await jwtVerify(token, firebaseKeys, {
    issuer: `https://securetoken.google.com/${PROJECT}`,
    audience: PROJECT,
  });
  if (!payload.sub) throw new HttpError(401, "no user");
  return payload.sub;
}

// ---------- Google access token for the service account --------------

const SA = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT") ?? "{}");
let cached: { token: string; exp: number } | null = null;

// OAuth "JWT bearer" flow: we sign a short JWT with the service
// account's private key, Google answers with a 1-hour access token.
async function googleToken(): Promise<string> {
  if (cached && cached.exp > Date.now() + 60_000) return cached.token;
  const key = await importPKCS8(SA.private_key, "RS256");
  const now = Math.floor(Date.now() / 1000);
  const assertion = await new SignJWT({
    scope: "https://www.googleapis.com/auth/firebase.messaging " +
      "https://www.googleapis.com/auth/datastore",
  })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(SA.client_email)
    .setSubject(SA.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  const j = await r.json();
  if (!r.ok) throw new Error(`google auth: ${JSON.stringify(j)}`);
  cached = { token: j.access_token, exp: Date.now() + j.expires_in * 1000 };
  return cached.token;
}

// ---------- 2. Firestore over REST ------------------------------------

// Firestore REST wraps every value in its type: {"stringValue": "hi"}.
function plain(v: any): any {
  if ("stringValue" in v) return v.stringValue;
  if ("integerValue" in v) return Number(v.integerValue);
  if ("doubleValue" in v) return v.doubleValue;
  if ("booleanValue" in v) return v.booleanValue;
  if ("timestampValue" in v) return v.timestampValue;
  if ("nullValue" in v) return null;
  if ("arrayValue" in v) return (v.arrayValue.values ?? []).map(plain);
  if ("mapValue" in v) return unwrap(v.mapValue.fields ?? {});
  return null;
}
function unwrap(fields: Record<string, any>): Doc {
  const o: Doc = {};
  for (const k in fields) o[k] = plain(fields[k]);
  return o;
}

async function getDoc(path: string): Promise<Doc | null> {
  const url = `${DB}/${path.split("/").map(encodeURIComponent).join("/")}`;
  const r = await fetch(url, {
    headers: { Authorization: `Bearer ${await googleToken()}` },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`firestore ${path}: ${r.status}`);
  return unwrap((await r.json()).fields ?? {});
}

// Tokens FCM says are dead (app uninstalled…) are removed from the user.
async function removeTokens(uid: string, tokens: string[]) {
  if (tokens.length === 0) return;
  await fetch(`${DB}:commit`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${await googleToken()}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      writes: [{
        transform: {
          document:
            `projects/${PROJECT}/databases/(default)/documents/users/${uid}`,
          fieldTransforms: [{
            fieldPath: "fcmTokens",
            removeAllFromArray: {
              values: tokens.map((t) => ({ stringValue: t })),
            },
          }],
        },
      }],
    }),
  });
}

const isFresh = (iso?: string) =>
  !!iso && Date.now() - Date.parse(iso) < FRESH_MS;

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
    testTitle: "CaptainLink",
    testBody: "إشعار تجربة: الإشعارات شغالة على الموبايل ده ✓",
  },
};

class HttpError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

// ---------- 4. Send with FCM HTTP v1 ----------------------------------

async function send(
  to: Doc & { uid: string },
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<number> {
  const tokens: string[] = to.fcmTokens ?? [];
  const dead: string[] = [];
  let sent = 0;
  for (const token of tokens) {
    const r = await fetch(
      `https://fcm.googleapis.com/v1/projects/${PROJECT}/messages:send`,
      {
        method: "POST",
        headers: {
          Authorization: `Bearer ${await googleToken()}`,
          "Content-Type": "application/json",
        },
        // L8 "notification & data" message: Android shows the
        // notification by itself; `data.route` tells the app which
        // screen to open when it's tapped.
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body },
            data,
            android: { priority: "high" },
          },
        }),
      },
    );
    if (r.ok) sent++;
    // 404 UNREGISTERED = app uninstalled / token replaced. (Not 400: that
    // could be OUR mistake, and we'd delete good tokens.)
    else if (r.status === 404) dead.push(token);
    else console.error("fcm", r.status, await r.text());
  }
  await removeTokens(to.uid, dead);
  return sent;
}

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

function json(o: unknown, status = 200) {
  return new Response(JSON.stringify(o), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
