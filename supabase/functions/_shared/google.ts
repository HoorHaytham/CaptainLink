// Shared by the Edge Functions `push` and `summary`.
// Folders starting with "_" are not deployed as functions themselves;
// they are bundled into each function that imports them.
//
// Secret (Supabase → Edge Functions → Secrets, never in git):
//   FCM_SERVICE_ACCOUNT = the Firebase service account JSON.
// It lets us act as the server: read/write Firestore (rules don't apply
// to it, so every permission check in the functions matters) and send FCM.

import {
  createRemoteJWKSet,
  importPKCS8,
  jwtVerify,
  SignJWT,
} from "npm:jose@5.9.6";

export const PROJECT = "captain-link-c95e6";
export const DB =
  `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
export const FRESH_MS = 2 * 60 * 1000; // a chat/finish push only for NEW events

export type Lang = "en" | "ar";
export type Doc = Record<string, any>;

// ---------- 1. Who is calling? ----------------------------------------

// Google's public keys for Firebase ID tokens (cached by jose).
const firebaseKeys = createRemoteJWKSet(
  new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com",
  ),
);

export async function callerUid(req: Request): Promise<string> {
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
export async function googleToken(): Promise<string> {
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
export function plain(v: any): any {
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
export function unwrap(fields: Record<string, any>): Doc {
  const o: Doc = {};
  for (const k in fields) o[k] = plain(fields[k]);
  return o;
}

export async function getDoc(path: string): Promise<Doc | null> {
  const url = `${DB}/${path.split("/").map(encodeURIComponent).join("/")}`;
  const r = await fetch(url, {
    headers: { Authorization: `Bearer ${await googleToken()}` },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`firestore ${path}: ${r.status}`);
  return unwrap((await r.json()).fields ?? {});
}

// Tokens FCM says are dead (app uninstalled…) are removed from the user.
export async function removeTokens(uid: string, tokens: string[]) {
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

export const isFresh = (iso?: string) =>
  !!iso && Date.now() - Date.parse(iso) < FRESH_MS;

export class HttpError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

// ---------- 4. Send with FCM HTTP v1 ----------------------------------

export async function send(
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

export function json(o: unknown, status = 200) {
  return new Response(JSON.stringify(o), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

// ---------- More Firestore REST (used by `summary`) ------------------

/** Docs of a subcollection with `field >= value` (e.g. workouts since). */
export async function queryFrom(
  parentPath: string,
  collectionId: string,
  field: string,
  sinceIso: string,
): Promise<Doc[]> {
  const r = await fetch(`${DB}/${parentPath}:runQuery`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${await googleToken()}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId }],
        where: {
          fieldFilter: {
            field: { fieldPath: field },
            op: "GREATER_THAN_OR_EQUAL",
            value: { timestampValue: sinceIso },
          },
        },
        orderBy: [{ field: { fieldPath: field } }],
      },
    }),
  });
  if (!r.ok) throw new Error(`query ${collectionId}: ${r.status}`);
  const rows: any[] = await r.json();
  return rows.filter((x) => x.document).map((x) =>
    unwrap(x.document.fields ?? {})
  );
}

// The reverse of plain(): a JS value → Firestore's typed value.
function typed(v: any): any {
  if (v === null || v === undefined) return { nullValue: null };
  if (typeof v === "string") return { stringValue: v };
  if (typeof v === "boolean") return { booleanValue: v };
  if (typeof v === "number") {
    return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  }
  if (Array.isArray(v)) return { arrayValue: { values: v.map(typed) } };
  return { mapValue: { fields: typedFields(v) } };
}
function typedFields(o: Doc) {
  const f: Record<string, any> = {};
  for (const k in o) f[k] = typed(o[k]);
  return f;
}

/** Writes a whole doc and stamps `stampField` with Google's clock. */
export async function setDoc(path: string, data: Doc, stampField: string) {
  const r = await fetch(`${DB}:commit`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${await googleToken()}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      writes: [{
        update: {
          name: `projects/${PROJECT}/databases/(default)/documents/${path}`,
          fields: typedFields(data),
        },
        updateTransforms: [{
          fieldPath: stampField,
          setToServerValue: "REQUEST_TIME",
        }],
      }],
    }),
  });
  if (!r.ok) throw new Error(`write ${path}: ${r.status} ${await r.text()}`);
}
