// The facts for the weekly summary: plain maths, no AI, so it can be
// unit tested (facts_test.ts) and the model never has to count.

import type { Doc } from "../_shared/google.ts";

export const DAY = 24 * 60 * 60 * 1000;

type SetLog = {
  exercise: string;
  weight?: number;
  reps?: number;
  seconds?: number;
  levelUp?: boolean;
};
export type Workout = {
  date: string;
  dayName?: string;
  sets?: SetLog[];
  finishedAt?: string;
};

// The best set of one exercise in one session: heaviest, then most reps
// (or longest, for timed exercises).
type Top = { weight: number; amount: number };
const better = (a: Top, b: Top) =>
  a.weight !== b.weight ? a.weight > b.weight : a.amount > b.amount;
const same = (a: Top, b: Top) => a.weight === b.weight && a.amount === b.amount;

function topSets(w: Workout): Map<string, Top> {
  const tops = new Map<string, Top>();
  for (const s of w.sets ?? []) {
    const t = { weight: s.weight ?? 0, amount: s.reps ?? s.seconds ?? 0 };
    const old = tops.get(s.exercise);
    if (!old || better(t, old)) tops.set(s.exercise, t);
  }
  return tops;
}

const show = (t: Top) => `${t.weight ? `${t.weight} kg × ` : ""}${t.amount}`;

export function facts(all: Workout[], weekStartMs: number, now: number, link: Doc) {
  const week = all.filter((w) => Date.parse(w.date) >= weekStartMs);
  const before = all.filter((w) => Date.parse(w.date) < weekStartMs);

  // Which days of the week (1..7) had a session, and how many have passed.
  const dayOf = (iso: string) =>
    Math.floor((Date.parse(iso) - weekStartMs) / DAY) + 1;
  const trainedDays = [...new Set(week.map((w) => dayOf(w.date)))];
  const daysPassed = Math.min(7, Math.floor((now - weekStartMs) / DAY) + 1);

  // Level ups this week (SPEC §5: top of the rep range reached).
  const levelUps = [
    ...new Set(
      week.flatMap((w) => (w.sets ?? []).filter((s) => s.levelUp))
        .map((s) => s.exercise),
    ),
  ];

  // Personal bests: this week's top set beats every earlier session.
  const bestBefore = new Map<string, Top>();
  for (const w of before) {
    for (const [ex, t] of topSets(w)) {
      const b = bestBefore.get(ex);
      if (!b || better(t, b)) bestBefore.set(ex, t);
    }
  }
  const bests: string[] = [];
  for (const w of week) {
    for (const [ex, t] of topSets(w)) {
      const b = bestBefore.get(ex);
      if (b && better(t, b)) {
        bests.push(`${ex}: ${show(t)} (was ${show(b)})`);
        bestBefore.set(ex, t);
      }
    }
  }

  // Stalled: the last 3 sessions of an exercise have the SAME top set
  // and no level up (a hint to change something).
  const history = new Map<string, Top[]>();
  for (const w of all) {
    for (const [ex, t] of topSets(w)) {
      history.set(ex, [...(history.get(ex) ?? []), t]);
    }
  }
  const stalled: string[] = [];
  for (const [ex, tops] of history) {
    const last = tops.slice(-3);
    if (
      last.length === 3 && same(last[0], last[1]) && same(last[1], last[2]) &&
      !levelUps.includes(ex)
    ) stalled.push(`${ex}: ${show(last[2])} for 3 sessions`);
  }

  // Pace, counted here so the model never judges it: by today the
  // client "should" have done target × daysPassed / 7 sessions
  // (rounded down, so day 1 of a 3-a-week plan expects 0).
  const expectedByNow = Math.floor(
    (link.weeklyTarget * daysPassed) / 7,
  );
  const behindPace = Math.max(0, expectedByNow - week.length);

  return {
    weeklyTarget: link.weeklyTarget,
    sessionsDone: week.length,
    behindPace, // 0 = on track; otherwise sessions short for today
    daysPassed,
    daysLeft: 7 - daysPassed,
    trainedDays, // day numbers 1..7 of this week
    sessions: week.map((w) => ({
      day: dayOf(w.date),
      dayName: w.dayName ?? "",
      sets: (w.sets ?? []).length,
    })),
    levelUps,
    personalBests: bests,
    stalled,
    sessionsBeforeThisWeek: before.length,
  };
}

