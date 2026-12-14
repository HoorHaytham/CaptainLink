// Run: npx deno@2 test supabase/functions/summary/
import { assertEquals } from "jsr:@std/assert@1";
import { DAY, facts, type Workout } from "./facts.ts";

const start = Date.parse("2026-12-05T22:00:00Z"); // Sat midnight in Cairo
const at = (days: number) => new Date(start + days * DAY + 3600e3).toISOString();
const bench = (weight: number, reps: number, levelUp = false) => ({
  exercise: "Bench Press",
  weight,
  reps,
  levelUp,
});
const done = (days: number, ...sets: Workout["sets"] & {}) => ({
  date: at(days),
  dayName: "Push",
  sets,
  finishedAt: at(days),
});

Deno.test("counts sessions, days and level ups of THIS week only", () => {
  const f = facts(
    [done(-7, bench(60, 10)), done(0, bench(60, 12, true)), done(3, bench(60, 8))],
    start,
    start + 4 * DAY,
    { weeklyTarget: 3 },
  );
  assertEquals(f.sessionsDone, 2);
  assertEquals(f.trainedDays, [1, 4]);
  assertEquals(f.daysPassed, 5);
  assertEquals(f.levelUps, ["Bench Press"]);
  assertEquals(f.sessionsBeforeThisWeek, 1);
});

Deno.test("a personal best beats every earlier session", () => {
  const f = facts(
    [done(-10, bench(60, 10)), done(-3, bench(62.5, 8)), done(1, bench(65, 6))],
    start,
    start + 2 * DAY,
    { weeklyTarget: 3 },
  );
  assertEquals(f.personalBests, ["Bench Press: 65 kg × 6 (was 62.5 kg × 8)"]);
});

Deno.test("stalled = same top set 3 sessions in a row, no level up", () => {
  const f = facts(
    [done(-8, bench(60, 8)), done(-4, bench(60, 8)), done(1, bench(60, 8))],
    start,
    start + 2 * DAY,
    { weeklyTarget: 3 },
  );
  assertEquals(f.stalled, ["Bench Press: 60 kg × 8 for 3 sessions"]);
  assertEquals(f.personalBests, []);
});

Deno.test("pace is counted, not guessed by the model", () => {
  // Ahmed: 2 a week, 1 done on day 3 of 7 → expected 0 → on track.
  const onTrack = facts([done(2, bench(40, 12))], start, start + 2 * DAY, {
    weeklyTarget: 2,
  });
  assertEquals(onTrack.behindPace, 0);
  // 3 a week, none done by day 5 → expected floor(15 / 7) = 2 → 2 behind.
  const late = facts([], start, start + 4 * DAY, { weeklyTarget: 3 });
  assertEquals(late.behindPace, 2);
  // Ahead of pace never goes negative.
  const ahead = facts(
    [done(0, bench(40, 8)), done(1, bench(40, 8))],
    start,
    start + DAY,
    { weeklyTarget: 3 },
  );
  assertEquals(ahead.behindPace, 0);
});
