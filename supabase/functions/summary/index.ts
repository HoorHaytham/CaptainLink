// Supabase Edge Function "summary" (Deno + TypeScript): the AI feature.
//
// A Pro coach taps "Write this week's summary" on a client's page. The
// app sends { linkId, week, weekStart }. We then:
//   1. check WHO is calling (Firebase ID token) and that they are the
//      coach of an active link, on a paid tier (SPEC §7: Pro and above),
//   2. read the week's workouts + the plan from Firestore,
//   3. COUNT the facts ourselves (sessions vs target, level ups, bests,
//      stalled exercises): a language model is bad at arithmetic,
//   4. ask Gemini to turn those facts into a short summary, as JSON,
//   5. save it in summaries/{linkId}_{week} and push "ready" to the coach.
//
// Secrets (Supabase → Edge Functions → Secrets, never in the app or git):
//   GEMINI_API_KEY       from Google AI Studio
//   FCM_SERVICE_ACCOUNT  (shared with `push`, see ../_shared/google.ts)
// Privacy: Gemini gets NO names or emails, only numbers and exercise names.

import {
  callerUid,
  type Doc,
  getDoc,
  HttpError,
  json,
  type Lang,
  queryFrom,
  send,
  setDoc,
} from "../_shared/google.ts";
import { DAY, facts, type Workout } from "./facts.ts";

const MODEL = Deno.env.get("GEMINI_MODEL") ?? "gemini-3.5-flash-lite";
const SAFE = /^[A-Za-z0-9_-]{1,200}$/;
const PAID = ["pro", "studio", "unlimited"];
const REUSE_MS = 5 * 60 * 1000; // same week asked again within 5 min → reuse

// ---------- 3. The facts: see facts.ts ------------------------------

// ---------- 4. Gemini ---------------------------------------------------

// The shape we want back. Gemini must answer with exactly this JSON.
const SCHEMA = {
  type: "OBJECT",
  properties: {
    headline: { type: "STRING" },
    sessions: { type: "STRING" },
    wins: { type: "ARRAY", items: { type: "STRING" } },
    stalled: { type: "ARRAY", items: { type: "STRING" } },
    missed: { type: "STRING" },
    focus: { type: "STRING" },
  },
  required: ["headline", "sessions", "wins", "stalled", "missed", "focus"],
};

function instructions(lang: Lang, focusFor: "thisWeek" | "nextWeek") {
  return [
    "You help a personal trainer. Write a SHORT weekly summary of one client for the trainer.",
    "Use ONLY the facts in the JSON. Never invent numbers, exercises or days. The numbers are already counted: copy them.",
    "headline: one line, how the week is going.",
    "sessions: sessionsDone vs weeklyTarget, and how many days are left.",
    "wins: level ups and personal bests, one per item. If there are none, give ONE concrete win that is true in the facts (e.g. sessions done, a day trained, consistency). Never leave wins empty when sessionsDone > 0.",
    "stalled: the stalled exercises, one per item, with a short tip (empty if none).",
    "missed: if behindPace > 0, one line saying the client is behindPace session(s) behind for this point of the week; if behindPace is 0, an empty string. Never judge the pace yourself.",
    focusFor === "thisWeek"
      ? "focus: ONE concrete focus for the rest of THIS week (days are still left)."
      : "focus: ONE concrete focus for NEXT week (this week is over or almost over).",
    "Each line under 15 words. Friendly, direct, no emojis.",
    lang === "ar"
      ? "Write in clear Modern Standard Arabic (fusha), not dialect. Keep exercise names in English."
      : "Write in English.",
  ].join("\n");
}

async function askGemini(
  input: unknown,
  lang: Lang,
  focusFor: "thisWeek" | "nextWeek",
) {
  const key = Deno.env.get("GEMINI_API_KEY");
  if (!key) throw new Error("GEMINI_API_KEY is not set");
  const r = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
    {
      method: "POST",
      headers: { "x-goog-api-key": key, "Content-Type": "application/json" },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: instructions(lang, focusFor) }] },
        contents: [{ role: "user", parts: [{ text: JSON.stringify(input) }] }],
        generationConfig: {
          responseMimeType: "application/json",
          responseSchema: SCHEMA,
          temperature: 0.4,
        },
      }),
    },
  );
  if (r.status === 429) throw new HttpError(429, "AI is busy, try again soon");
  if (!r.ok) throw new Error(`gemini ${r.status}: ${await r.text()}`);
  const j = await r.json();
  const text = j.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!text) throw new Error(`gemini: empty answer ${JSON.stringify(j)}`);
  const out = JSON.parse(text);

  // Never trust the shape blindly: clean strings, cap the lists.
  const line = (v: unknown) => String(v ?? "").slice(0, 200);
  const list = (v: unknown) =>
    (Array.isArray(v) ? v : []).slice(0, 5).map(line).filter(Boolean);
  return {
    headline: line(out.headline),
    sessions: line(out.sessions),
    wins: list(out.wins),
    stalled: list(out.stalled),
    missed: line(out.missed),
    focus: line(out.focus),
  };
}

const READY = {
  en: { body: (n: string) => `AI summary for ${n} is ready` },
  ar: { body: (n: string) => `ملخص ${n} بالذكاء الاصطناعي جاهز` },
};

// ---------- The request -------------------------------------------------

Deno.serve(async (req) => {
  try {
    if (req.method !== "POST") throw new HttpError(405, "POST only");
    const me = await callerUid(req).catch(() => {
      throw new HttpError(401, "bad token");
    });
    const { linkId, week, weekStart, lang: asked } = await req.json() as {
      linkId: string;
      week: string; // "2026-12-05": the week's first day, for the doc id
      weekStart: string; // that day's midnight on the phone, as UTC ISO
      lang?: string; // the language the app shows right now
    };
    const now = Date.now();
    const weekStartMs = Date.parse(weekStart);
    if (
      !SAFE.test(linkId) || !/^\d{4}-\d{2}-\d{2}$/.test(week) ||
      isNaN(weekStartMs) || weekStartMs > now + DAY ||
      now - weekStartMs > 8 * DAY
    ) throw new HttpError(400, "bad request");

    // 1. The coach of this ACTIVE link, on a paid tier.
    const link = await getDoc(`links/${linkId}`);
    if (!link || link.coachId !== me) throw new HttpError(403, "not your client");
    if (link.status !== "active") throw new HttpError(409, "link not active");
    const [coach, client] = await Promise.all([
      getDoc(`users/${me}`),
      getDoc(`users/${link.clientId}`),
    ]);
    if (!coach || !PAID.includes(coach.tier)) {
      throw new HttpError(402, "Pro feature");
    }

    // Asked again a moment later (double tap): keep the one we have.
    const id = `${linkId}_${week}`;
    const old = await getDoc(`summaries/${id}`);
    if (old?.createdAt && now - Date.parse(old.createdAt) < REUSE_MS) {
      return json({ ok: true, reused: true });
    }

    // 2. This week + the 4 weeks before (for bests and stalled).
    const since = new Date(weekStartMs - 28 * DAY).toISOString();
    const workouts = (await queryFrom(`links/${linkId}`, "workouts", "date", since))
      .filter((w) => w.finishedAt) as Workout[];
    const plan = await getDoc(`plans/${linkId}`);

    // 3. + 4. Facts → Gemini (no names, no emails).
    // The app's current language wins over the saved profile setting.
    const lang: Lang = (asked ?? coach.lang) === "ar" ? "ar" : "en";
    const f = facts(workouts, weekStartMs, now, link);
    // "Focus this week" while 2+ days are left, else "next week" (#30).
    const focusFor = f.daysLeft >= 2 ? "thisWeek" : "nextWeek";
    const input = {
      facts: f,
      planDays: (plan?.days ?? []).map((d: Doc) => ({
        name: d.name,
        exercises: (d.exercises ?? []).map((e: Doc) => e.name),
      })),
    };
    const summary = await askGemini(input, lang, focusFor);

    // 5. Save (only this server can write summaries) and tell the coach.
    await setDoc(`summaries/${id}`, {
      linkId,
      coachId: link.coachId,
      clientId: link.clientId,
      week,
      lang,
      model: MODEL,
      ...summary,
      focusFor,
      sessionsDone: input.facts.sessionsDone,
      weeklyTarget: input.facts.weeklyTarget,
    }, "createdAt");

    await send(
      { ...coach, uid: me },
      "CaptainLink",
      READY[lang].body(client?.name ?? ""),
      { route: `/coach/clients/${linkId}`, linkId, kind: "summary" },
    ).catch((e) => console.error("push", e)); // a failed push is not fatal

    return json({ ok: true });
  } catch (e) {
    const status = e instanceof HttpError ? e.status : 500;
    if (status === 500) console.error(e); // details stay in the server log
    const msg = status === 500 ? "server error" : (e as Error).message;
    return json({ error: msg }, status);
  }
});
