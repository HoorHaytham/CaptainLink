// Firestore security rules tests (SPEC §10).
// Runs against the LOCAL emulator — never touches the real database.
// From the project root:
//   firebase emulators:exec --only firestore "npm --prefix test_rules test"
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  increment,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';

let env;
// Who's who in these tests.
const COACH = 'coach1';
const CLIENT = 'client1';
const EVE = 'eve'; // another client, linked to nobody
const LINK = `${COACH}_${CLIENT}`;

/** A Firestore that acts as a signed-in user (with their login email). */
const as = (uid) =>
  env.authenticatedContext(uid, { email: `${uid}@test.com` }).firestore();
/** Write test data while ignoring the rules (setup only). */
const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));

const openInvite = (extra = {}) => ({
  coachId: COACH,
  coachName: 'Coach',
  type: 'inGym',
  weeklyTarget: 3,
  weekStart: 6,
  email: null,
  status: 'open',
  ...extra,
});
const linkData = (extra = {}) => ({
  inviteId: 'inv1',
  coachId: COACH,
  clientId: CLIENT,
  type: 'inGym',
  status: 'active',
  weeklyTarget: 3,
  weekStart: 6,
  ...extra,
});

/** Coach pauses/resumes: link status + counter ±1 in one batch
 *  (like LinkService.setPaused). */
function pauseBatch(db, paused, { count = true, linkId = LINK } = {}) {
  const b = writeBatch(db);
  b.update(doc(db, 'links', linkId), { status: paused ? 'paused' : 'active' });
  if (count) {
    b.update(doc(db, 'users', COACH), {
      activeClientCount: increment(paused ? -1 : 1),
      countLink: linkId,
    });
  }
  return b.commit();
}

/** The client's accept: link + invite + coach counter +1 in one batch
 *  (like InviteService.accept). */
function acceptBatch(db, uid, inviteId, linkOverrides = {}, { bump = true } = {}) {
  const b = writeBatch(db);
  if (bump) b.update(doc(db, 'users', COACH), { activeClientCount: increment(1) });
  b.set(doc(db, 'links', `${COACH}_${uid}`), {
    ...linkData({ inviteId, clientId: uid }),
    ...linkOverrides,
    createdAt: serverTimestamp(),
  });
  b.update(doc(db, 'invites', inviteId), { status: 'accepted', acceptedBy: uid });
  return b.commit();
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'captain-link-c95e6',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await seed(async (db) => {
    for (const [uid, role] of [[COACH, 'coach'], [CLIENT, 'client'], [EVE, 'client']]) {
      await setDoc(doc(db, 'users', uid), { name: uid, email: `${uid}@test.com`, role });
    }
  });
});

describe('users', () => {
  test('you can rename yourself but never change your role', async () => {
    await assertSucceeds(updateDoc(doc(as(CLIENT), 'users', CLIENT), { name: 'New' }));
    await assertFails(updateDoc(doc(as(CLIENT), 'users', CLIENT), { role: 'coach' }));
  });
  test('a coach can read a linked client, not a stranger', async () => {
    await seed((db) => setDoc(doc(db, 'links', LINK), linkData()));
    await assertSucceeds(getDoc(doc(as(COACH), 'users', CLIENT)));
    await assertFails(getDoc(doc(as(COACH), 'users', EVE)));
  });
});

describe('exercise edits', () => {
  test('only the coach writes their own photo + steps, with a checked shape', async () => {
    const ref = (who, coach) => doc(as(who), 'library', coach, 'edits', 'ex1');
    await assertSucceeds(setDoc(ref(COACH, COACH), { photoUrl: 'https://x/y.jpg', steps: 'Step one' }));
    await assertSucceeds(getDoc(ref(COACH, COACH)));
    await assertFails(getDoc(ref(CLIENT, COACH)));
    await assertFails(setDoc(ref(CLIENT, COACH), { steps: 'hi' }));
    await assertFails(setDoc(ref(COACH, COACH), { steps: 'x', extra: 1 }));
    await assertFails(setDoc(ref(COACH, COACH), { steps: 'x'.repeat(2001) }));
  });
  test('name, description and video fields are allowed, with limits', async () => {
    const ref = doc(as(COACH), 'library', COACH, 'edits', 'ex2');
    await assertSucceeds(setDoc(ref, {
      name: 'سكوات', note: 'Slow down', youtube: 'https://youtu.be/v1',
      videoUrl: 'https://x/videos/a.mp4',
    }));
    await assertFails(setDoc(ref, { name: 'x'.repeat(61) }));
    await assertFails(setDoc(ref, { note: 'x'.repeat(501) }));
    await assertFails(setDoc(ref, { youtube: 5 }));
  });
  test('a custom exercise may have a typed body part, up to 40 letters', async () => {
    const ref = doc(as(COACH), 'library', COACH, 'exercises', 'c1');
    await assertSucceeds(setDoc(ref, { name: 'Band pull', bodyPart: 'Rotator cuff' }));
    await assertFails(setDoc(ref, { name: 'Band pull', bodyPart: 'x'.repeat(41) }));
  });
});

describe('invites', () => {
  test('only coaches can create invites, only for themselves', async () => {
    await assertSucceeds(setDoc(doc(as(COACH), 'invites', 'a'), openInvite()));
    await assertFails(setDoc(doc(as(CLIENT), 'invites', 'b'), openInvite({ coachId: CLIENT })));
    await assertFails(setDoc(doc(as(COACH), 'invites', 'c'), openInvite({ coachId: 'someoneElse' })));
  });
  test('a taken invite code can not be overwritten (the app retries)', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'K7P2QX'), openInvite({ coachId: 'someoneElse' })));
    await assertFails(setDoc(doc(as(COACH), 'invites', 'K7P2QX'), openInvite()));
    await seed((db) => setDoc(doc(db, 'invites', 'MINE22'), openInvite({ status: 'accepted' })));
    await assertFails(setDoc(doc(as(COACH), 'invites', 'MINE22'), openInvite()));
  });
  test('a QR invite works once: the second person is refused', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'inv1'), openInvite()));
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'inv1'));
    await assertFails(acceptBatch(as(EVE), EVE, 'inv1'));
  });
  test('an email invite can only be accepted by that email', async () => {
    await seed((db) =>
      setDoc(doc(db, 'invites', 'inv1'), openInvite({ email: `${CLIENT}@test.com` })),
    );
    await assertFails(acceptBatch(as(EVE), EVE, 'inv1'));
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'inv1'));
  });
  test('the link must copy the invite (no upgrading yourself to remote)', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'inv1'), openInvite()));
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'inv1', { type: 'remote' }));
  });
  test('a coach cannot accept their own invite', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'inv1'), openInvite()));
    await assertFails(acceptBatch(as(COACH), COACH, 'inv1'));
  });
});

describe('tier limit (SPEC §7)', () => {
  beforeEach(() => seed((db) => setDoc(doc(db, 'invites', 'inv1'), openInvite())));
  const coachCount = async () => {
    let n;
    await seed(async (db) => { n = (await getDoc(doc(db, 'users', COACH))).data().activeClientCount; });
    return n;
  };

  test('accepting adds +1 to the coach counter', async () => {
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'inv1'));
    if ((await coachCount()) !== 1) throw new Error('counter not 1');
  });
  test('a free coach with 3 clients is full; a pro coach is not', async () => {
    await seed((db) => updateDoc(doc(db, 'users', COACH), { activeClientCount: 3 }));
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'inv1'));
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'inv1'));
  });
  test('you cannot join without counting yourself', async () => {
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'inv1', {}, { bump: false }));
  });
  test('nobody can edit the counter by hand', async () => {
    await assertFails(updateDoc(doc(as(CLIENT), 'users', COACH), { activeClientCount: increment(1) }));
    await assertFails(updateDoc(doc(as(COACH), 'users', COACH), { activeClientCount: 0 }));
  });
  test('a coach picks a plan, but never below their active clients', async () => {
    await seed((db) => updateDoc(doc(db, 'users', COACH), { activeClientCount: 4, tier: 'pro' }));
    await assertFails(updateDoc(doc(as(COACH), 'users', COACH), { tier: 'free' }));
    await assertFails(updateDoc(doc(as(COACH), 'users', COACH), { tier: 'gold' }));
    await assertFails(updateDoc(doc(as(CLIENT), 'users', CLIENT), { tier: 'pro' }));
    await assertSucceeds(updateDoc(doc(as(COACH), 'users', COACH), { tier: 'studio' }));
    await seed((db) => updateDoc(doc(db, 'users', COACH), { activeClientCount: 3 }));
    await assertSucceeds(updateDoc(doc(as(COACH), 'users', COACH), { tier: 'free' }));
  });
});

describe('links', () => {
  beforeEach(() =>
    seed((db) =>
      setDoc(doc(db, 'links', LINK), linkData({
        nextSession: { at: Timestamp.now(), confirmed: false },
      })),
    ),
  );
  test('only the two members can read a link', async () => {
    await assertSucceeds(getDoc(doc(as(CLIENT), 'links', LINK)));
    await assertFails(getDoc(doc(as(EVE), 'links', LINK)));
  });
  test('the client can confirm the session time, not move it', async () => {
    const db = as(CLIENT);
    await assertSucceeds(updateDoc(doc(db, 'links', LINK), { 'nextSession.confirmed': true }));
    await assertFails(updateDoc(doc(db, 'links', LINK), { 'nextSession.at': Timestamp.now() }));
    await assertFails(updateDoc(doc(db, 'links', LINK), { weeklyTarget: 1 }));
  });
  test('confirmed must be true/false, so nobody can break the other phone', async () => {
    // The app reads `confirmed` as a bool: a string would crash it.
    await assertFails(updateDoc(doc(as(CLIENT), 'links', LINK), { 'nextSession.confirmed': 'yes' }));
    await assertFails(updateDoc(doc(as(COACH), 'links', LINK), { 'nextSession.confirmed': 'yes' }));
  });
  test('a paused link is read-only, except un-pausing', async () => {
    const db = as(COACH);
    await seed((d) => updateDoc(doc(d, 'users', COACH), { activeClientCount: 1 }));
    await assertSucceeds(pauseBatch(db, true));
    await assertFails(updateDoc(doc(db, 'links', LINK), { weeklyTarget: 5 }));
    await assertFails(setDoc(doc(db, 'plans', LINK), { version: 1, days: [] }));
    await assertSucceeds(pauseBatch(db, false));
  });
  test('the coach changes target and week start, within limits', async () => {
    const db = as(COACH);
    await assertSucceeds(updateDoc(doc(db, 'links', LINK), { weeklyTarget: 4, weekStart: 1 }));
    await assertFails(updateDoc(doc(db, 'links', LINK), { weeklyTarget: 9 }));
  });
});

describe('remove a client (link ended), then join again', () => {
  beforeEach(() =>
    seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData());
      await updateDoc(doc(db, 'users', COACH), { activeClientCount: 1 });
      await setDoc(doc(db, 'invites', 'inv2'), openInvite());
    }),
  );
  const endBatch = (db) => {
    const b = writeBatch(db);
    b.update(doc(db, 'links', LINK), { status: 'ended' });
    b.update(doc(db, 'users', COACH), { activeClientCount: increment(-1), countLink: LINK });
    return b.commit();
  };
  test('the coach ends the link and frees the seat in one batch', async () => {
    await assertFails(updateDoc(doc(as(CLIENT), 'links', LINK), { status: 'ended' }));
    await assertSucceeds(endBatch(as(COACH)));
  });
  test('a removed client can accept a new invite (the link starts fresh)', async () => {
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'inv2')); // still active: no
    await endBatch(as(COACH));
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'inv2'));
  });
  test('ended is final for the coach (no reopening without an invite)', async () => {
    await endBatch(as(COACH));
    await assertFails(pauseBatch(as(COACH), false));
  });
});

describe('pause and resume (SPEC §7 "paused, never cut off")', () => {
  beforeEach(() =>
    seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData());
      await updateDoc(doc(db, 'users', COACH), { activeClientCount: 1 });
    }),
  );
  test('pausing must free the seat in the same batch', async () => {
    await assertFails(pauseBatch(as(COACH), true, { count: false }));
    await assertSucceeds(pauseBatch(as(COACH), true));
  });
  test('the counter cannot drop without a client really being paused', async () => {
    await assertFails(
      updateDoc(doc(as(COACH), 'users', COACH), { activeClientCount: increment(-1), countLink: LINK }),
    );
  });
  test('resuming needs a free seat', async () => {
    await assertSucceeds(pauseBatch(as(COACH), true)); // count 1 -> 0
    await seed((db) => updateDoc(doc(db, 'users', COACH), { activeClientCount: 3 })); // free: full
    await assertFails(pauseBatch(as(COACH), false));
    await seed((db) => updateDoc(doc(db, 'users', COACH), { activeClientCount: 2 }));
    await assertSucceeds(pauseBatch(as(COACH), false));
  });
  test('the client cannot pause or resume', async () => {
    await assertFails(updateDoc(doc(as(CLIENT), 'links', LINK), { status: 'paused' }));
  });
});

describe('session packages (SPEC §5, Pro)', () => {
  const pkg = { package: { total: 10, left: 10, confirmed: false } };
  beforeEach(() => seed((db) => setDoc(doc(db, 'links', LINK), linkData())));

  test('a free coach cannot sell packages; a pro coach can', async () => {
    await assertFails(updateDoc(doc(as(COACH), 'links', LINK), pkg));
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await assertSucceeds(updateDoc(doc(as(COACH), 'links', LINK), pkg));
    await assertFails(
      updateDoc(doc(as(COACH), 'links', LINK), { package: { total: 5, left: 9, confirmed: false } }),
    );
  });
  test('a remote client never gets a package, even from a pro coach', async () => {
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await seed((db) => updateDoc(doc(db, 'links', LINK), { type: 'remote' }));
    await assertFails(updateDoc(doc(as(COACH), 'links', LINK), pkg));
  });
  test('the client confirms, but cannot change the numbers', async () => {
    await seed((db) => updateDoc(doc(db, 'links', LINK), pkg));
    await assertFails(updateDoc(doc(as(CLIENT), 'links', LINK), { 'package.left': 20 }));
    await assertSucceeds(updateDoc(doc(as(CLIENT), 'links', LINK), { 'package.confirmed': true }));
  });
  test('the client cannot invent a package the coach never made', async () => {
    // No package on the link: "confirming" one would create it.
    await assertFails(
      updateDoc(doc(as(CLIENT), 'links', LINK), { package: { confirmed: true } }),
    );
  });
  test('finishing a session uses one, even after the coach went back to free', async () => {
    await seed((db) => updateDoc(doc(db, 'links', LINK), pkg));
    await assertSucceeds(updateDoc(doc(as(COACH), 'links', LINK), { 'package.left': 9 }));
    await assertFails(updateDoc(doc(as(COACH), 'links', LINK), { 'package.left': 20 }));
  });
});

describe('package in the invite (decided Dec 14)', () => {
  const full = { package: { total: 10, left: 10, confirmed: false } };
  test('only a pro coach, only for an in-gym client, 1 to 200 sessions', async () => {
    const create = (extra) => setDoc(doc(as(COACH), 'invites', 'p1'), openInvite(extra));
    await assertFails(create({ packageSessions: 10 })); // free tier
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await assertFails(create({ packageSessions: 10, type: 'remote' }));
    await assertFails(create({ packageSessions: 0 }));
    await assertFails(create({ packageSessions: 201 }));
    await assertSucceeds(create({ packageSessions: 10 }));
  });
  test('the client joins with exactly that package, full', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'p1'), openInvite({ packageSessions: 10 })));
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'p1')); // dropped it
    await assertFails(
      acceptBatch(as(CLIENT), CLIENT, 'p1', { package: { total: 50, left: 50, confirmed: false } }),
    );
    await assertFails(
      acceptBatch(as(CLIENT), CLIENT, 'p1', { package: { total: 10, left: 9, confirmed: false } }),
    );
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'p1', full));
  });
  test('no package in the invite = the client cannot add one', async () => {
    await seed((db) => setDoc(doc(db, 'invites', 'p1'), openInvite()));
    await assertFails(acceptBatch(as(CLIENT), CLIENT, 'p1', full));
    await assertSucceeds(acceptBatch(as(CLIENT), CLIENT, 'p1'));
  });
});

describe('assessments (SPEC §5, Pro)', () => {
  const path = (id) => ['links', LINK, 'assessments', id];
  const a = (extra = {}) => ({
    date: Timestamp.now(),
    source: 'template',
    results: { weight: 80.5 },
    custom: [],
    note: '',
    filePath: null,
    fileName: null,
    photoPaths: [],
    ...extra,
  });
  beforeEach(() => seed((db) => setDoc(doc(db, 'links', LINK), linkData())));

  test('only a pro coach writes them', async () => {
    await assertFails(setDoc(doc(as(COACH), ...path('a1')), a()));
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await assertSucceeds(setDoc(doc(as(COACH), ...path('a1')), a()));
    await assertFails(setDoc(doc(as(CLIENT), ...path('a2')), a()));
  });
  test('both people of the link read them; nobody else', async () => {
    await seed((db) => setDoc(doc(db, ...path('a1')), a()));
    await assertSucceeds(getDoc(doc(as(CLIENT), ...path('a1'))));
    await assertSucceeds(getDocs(collection(as(COACH), 'links', LINK, 'assessments')));
    await assertFails(getDoc(doc(as(EVE), ...path('a1'))));
  });
  test('a file must be in this assessment’s folder', async () => {
    await seed((db) => updateDoc(doc(db, 'users', COACH), { tier: 'pro' }));
    await assertSucceeds(
      setDoc(doc(as(COACH), ...path('a1')), a({ source: 'file', filePath: `${LINK}/a1/report.pdf` })),
    );
    await assertFails(
      setDoc(doc(as(COACH), ...path('a2')), a({ source: 'file', filePath: 'other_link/x/report.pdf' })),
    );
  });
  test('no new assessments on a paused link', async () => {
    await seed(async (db) => {
      await updateDoc(doc(db, 'users', COACH), { tier: 'pro' });
      await updateDoc(doc(db, 'links', LINK), { status: 'paused' });
    });
    await assertFails(setDoc(doc(as(COACH), ...path('a1')), a()));
  });
});

describe('plans', () => {
  test('in-gym client can NOT read the plan; remote client can (read-only)', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData({ type: 'inGym' }));
      await setDoc(doc(db, 'plans', LINK), { version: 1, days: [] });
    });
    await assertSucceeds(getDoc(doc(as(COACH), 'plans', LINK)));
    await assertFails(getDoc(doc(as(CLIENT), 'plans', LINK)));

    await seed((db) => updateDoc(doc(db, 'links', LINK), { type: 'remote' }));
    await assertSucceeds(getDoc(doc(as(CLIENT), 'plans', LINK)));
    await assertFails(setDoc(doc(as(CLIENT), 'plans', LINK), { version: 2, days: [] }));
  });
});

describe('workouts', () => {
  const w = (uid, extra = {}) => ({
    dayId: 'd1',
    dayName: 'Push',
    loggedBy: uid,
    date: Timestamp.now(),
    sets: [],
    notes: '',
    edited: false,
    createdAt: serverTimestamp(),
    ...extra,
  });
  const path = (id) => ['links', LINK, 'workouts', id];

  test('coach logs; in-gym client cannot; remote client can', async () => {
    await seed((db) => setDoc(doc(db, 'links', LINK), linkData({ type: 'inGym' })));
    await assertSucceeds(setDoc(doc(as(COACH), ...path('w1')), w(COACH)));
    await assertFails(setDoc(doc(as(CLIENT), ...path('w2')), w(CLIENT)));

    await seed((db) => updateDoc(doc(db, 'links', LINK), { type: 'remote' }));
    await assertSucceeds(setDoc(doc(as(CLIENT), ...path('w3')), w(CLIENT)));
  });
  test('you cannot log in someone else’s name or fake the time', async () => {
    await seed((db) => setDoc(doc(db, 'links', LINK), linkData()));
    await assertFails(setDoc(doc(as(COACH), ...path('w1')), w(CLIENT)));
    await assertFails(
      setDoc(doc(as(COACH), ...path('w2')), w(COACH, { createdAt: Timestamp.now() })),
    );
  });
  test('only the logger edits, only within 24 h, and must mark "edited"', async () => {
    const old = Timestamp.fromMillis(Date.now() - 25 * 3600 * 1000);
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData({ type: 'remote' }));
      await setDoc(doc(db, ...path('fresh')), { ...w(COACH), createdAt: Timestamp.now(), finishedAt: Timestamp.now() });
      await setDoc(doc(db, ...path('old')), { ...w(COACH), createdAt: old });
    });
    await assertFails(updateDoc(doc(as(CLIENT), ...path('fresh')), { notes: 'x', edited: true }));
    await assertFails(updateDoc(doc(as(COACH), ...path('fresh')), { notes: 'x' }));
    await assertSucceeds(updateDoc(doc(as(COACH), ...path('fresh')), { notes: 'x', edited: true }));
    await assertFails(updateDoc(doc(as(COACH), ...path('old')), { notes: 'x', edited: true }));
  });
  test('live session: sets while open, then Finish + package −1 in one batch', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData({ type: 'inGym', package: { total: 10, left: 4, confirmed: true } }));
      await setDoc(doc(db, ...path('live')), { ...w(COACH), createdAt: Timestamp.now() });
    });
    const coach = as(COACH);
    // Ticking sets before Finish does NOT need "edited".
    await assertSucceeds(updateDoc(doc(coach, ...path('live')), { sets: [{ exercise: 'Bench', weight: 60, reps: 12, levelUp: true }] }));
    // The client watching can't add sets to the coach's session.
    await assertFails(updateDoc(doc(as(CLIENT), ...path('live')), { sets: [] }));
    const b = writeBatch(coach);
    b.update(doc(coach, ...path('live')), { notes: 'good', finishedAt: serverTimestamp() });
    b.update(doc(coach, 'links', LINK), { 'package.left': 3 });
    await assertSucceeds(b.commit());
    // After Finish, a change without "edited" is refused.
    await assertFails(updateDoc(doc(coach, ...path('live')), { sets: [] }));
  });
  test('discard: the logger deletes an open session, never a finished one', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData({ type: 'remote' }));
      await setDoc(doc(db, ...path('open')), { ...w(CLIENT), createdAt: Timestamp.now() });
      await setDoc(doc(db, ...path('done')), { ...w(CLIENT), createdAt: Timestamp.now(), finishedAt: Timestamp.now() });
    });
    // The coach watching can't throw away the client's session.
    await assertFails(deleteDoc(doc(as(COACH), ...path('open'))));
    await assertFails(deleteDoc(doc(as(CLIENT), ...path('done'))));
    await assertSucceeds(deleteDoc(doc(as(CLIENT), ...path('open'))));
  });
  test('strangers cannot read a link’s workouts', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData());
      await setDoc(doc(db, ...path('w1')), { ...w(COACH), createdAt: Timestamp.now() });
    });
    await assertSucceeds(getDoc(doc(as(CLIENT), ...path('w1'))));
    await assertFails(getDoc(doc(as(EVE), ...path('w1'))));
  });
});

describe('custom exercises (library)', () => {
  const ex = (uid, id) => doc(as(uid), 'library', COACH, 'exercises', id);
  test('a coach writes and reads their own exercises', async () => {
    await assertSucceeds(setDoc(ex(COACH, 'e1'), { name: 'Sled push', note: '' }));
    await assertSucceeds(getDoc(ex(COACH, 'e1')));
  });
  test('nobody else can read or write them, not even a linked client', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData());
      await setDoc(doc(db, 'library', COACH, 'exercises', 'e1'), { name: 'Sled push' });
    });
    await assertFails(getDoc(ex(CLIENT, 'e1')));
    await assertFails(setDoc(ex(CLIENT, 'e2'), { name: 'Hack' }));
  });
  test('the name must be 1 to 60 characters', async () => {
    await assertFails(setDoc(ex(COACH, 'e1'), { name: '' }));
    await assertFails(setDoc(ex(COACH, 'e1'), { name: 'x'.repeat(61) }));
  });
});

describe('progress photos (SPEC §4)', () => {
  const photo = (extra = {}) => ({
    clientId: CLIENT,
    path: `${CLIENT}/p1.jpg`,
    sharedWithCoach: false,
    coachId: null,
    createdAt: Timestamp.now(),
    ...extra,
  });
  const p = (uid) => doc(as(uid), 'photos', 'p1');

  test('a new photo is private: the client reads it, the coach can not', async () => {
    await seed((db) => setDoc(doc(db, 'links', LINK), linkData()));
    await assertFails(setDoc(p(CLIENT), photo({ sharedWithCoach: true, coachId: COACH })));
    await assertSucceeds(setDoc(p(CLIENT), photo()));
    await assertSucceeds(getDoc(p(CLIENT)));
    await assertFails(getDoc(p(COACH)));
  });

  test('"Send to coach" works only with an active link; then the coach reads it', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData({ status: 'paused' }));
      await setDoc(doc(db, 'photos', 'p1'), photo());
    });
    const share = {
      sharedWithCoach: true, coachId: COACH, sharedPath: 'shared/x.jpg', sharedAt: serverTimestamp(),
    };
    // A made-up share time is refused (the push checks it's fresh).
    await seed((db) => updateDoc(doc(db, 'links', LINK), { status: 'active' }));
    await assertFails(updateDoc(p(CLIENT), { ...share, sharedAt: Timestamp.now() }));
    await seed((db) => updateDoc(doc(db, 'links', LINK), { status: 'paused' }));
    await assertFails(updateDoc(p(CLIENT), share)); // paused = read-only
    await seed((db) => updateDoc(doc(db, 'links', LINK), { status: 'active' }));
    await assertSucceeds(updateDoc(p(CLIENT), share));
    await assertSucceeds(getDoc(p(COACH)));
    // The coach's list query only asks for photos shared with them.
    const q = query(
      collection(as(COACH), 'photos'),
      where('coachId', '==', COACH),
      where('clientId', '==', CLIENT),
      where('sharedWithCoach', '==', true),
    );
    await assertSucceeds(getDocs(q));
    // Stop sharing: the coach loses access again.
    await assertSucceeds(updateDoc(p(CLIENT), { sharedWithCoach: false }));
    await assertFails(getDoc(p(COACH)));
  });

  test('nobody else can share, move or delete it', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'links', LINK), linkData());
      await setDoc(doc(db, 'links', `${COACH}_${EVE}`), linkData({ clientId: EVE }));
      await setDoc(doc(db, 'photos', 'p1'), photo());
    });
    await assertFails(getDoc(p(EVE)));
    await assertFails(updateDoc(p(EVE), { sharedWithCoach: true, coachId: COACH }));
    await assertFails(updateDoc(p(CLIENT), { path: 'eve/other.jpg' }));
    await assertFails(deleteDoc(p(COACH)));
    await assertSucceeds(deleteDoc(p(CLIENT)));
  });
});

describe('chat (SPEC §4)', () => {
  const m = (uid, id) => doc(as(uid), 'chats', LINK, 'messages', id);
  const text = (uid, t = 'hi') => ({
    senderId: uid,
    type: 'text',
    payload: { text: t },
    createdAt: serverTimestamp(),
  });
  beforeEach(() => seed((db) => setDoc(doc(db, 'links', LINK), linkData())));

  test('both link members chat; nobody else reads or writes', async () => {
    await assertSucceeds(setDoc(m(COACH, 'a'), text(COACH)));
    await assertSucceeds(setDoc(m(CLIENT, 'b'), text(CLIENT)));
    await assertSucceeds(getDoc(m(CLIENT, 'a')));
    await assertFails(getDoc(m(EVE, 'a')));
    await assertFails(setDoc(m(EVE, 'c'), text(EVE)));
    // Can't pretend to be the other person, or fake the time.
    await assertFails(setDoc(m(CLIENT, 'd'), text(COACH)));
    await assertFails(setDoc(m(CLIENT, 'e'), { ...text(CLIENT), createdAt: Timestamp.now() }));
  });

  test('a paused link is read-only', async () => {
    await seed((db) => updateDoc(doc(db, 'links', LINK), { status: 'paused' }));
    await assertFails(setDoc(m(CLIENT, 'a'), text(CLIENT)));
  });

  test('session-time card: coach sends, client only confirms', async () => {
    const card = (uid) => ({
      senderId: uid,
      type: 'sessionTime',
      payload: { at: Timestamp.now(), confirmed: false },
      createdAt: serverTimestamp(),
    });
    await assertFails(setDoc(m(CLIENT, 's0'), card(CLIENT)));
    await assertSucceeds(setDoc(m(COACH, 's1'), card(COACH)));
    await assertFails(updateDoc(m(CLIENT, 's1'), { 'payload.at': Timestamp.now() }));
    const confirm = { 'payload.confirmed': true, 'payload.confirmedAt': serverTimestamp() };
    await assertFails(updateDoc(m(COACH, 's1'), confirm));
    await assertFails(updateDoc(m(CLIENT, 's1'), { 'payload.confirmed': true })); // no time
    await assertSucceeds(updateDoc(m(CLIENT, 's1'), confirm));
    await assertFails(updateDoc(m(CLIENT, 's1'), confirm)); // once only
  });

  test('nudge check-in card: only the coach sends it (decided Dec 15)', async () => {
    const card = (uid) => ({
      senderId: uid,
      type: 'nudge',
      payload: { days: 8 },
      createdAt: serverTimestamp(),
    });
    await assertSucceeds(setDoc(m(COACH, 'n1'), card(COACH)));
    await assertFails(setDoc(m(CLIENT, 'n2'), card(CLIENT)));
    await assertFails(deleteDoc(m(COACH, 'n1'))); // stays, like text
  });

  test('media lives in my own folder; only I can delete it', async () => {
    const img = (uid, path) => ({
      senderId: uid,
      type: 'image',
      payload: { path },
      createdAt: serverTimestamp(),
    });
    await assertFails(setDoc(m(CLIENT, 'i0'), img(CLIENT, `${LINK}/${COACH}/x.jpg`)));
    await assertSucceeds(setDoc(m(CLIENT, 'i1'), img(CLIENT, `${LINK}/${CLIENT}/x.jpg`)));
    await assertFails(deleteDoc(m(COACH, 'i1')));
    await assertSucceeds(deleteDoc(m(CLIENT, 'i1')));
    // Text messages stay (only media can be deleted).
    await assertSucceeds(setDoc(m(CLIENT, 't1'), text(CLIENT)));
    await assertFails(deleteDoc(m(CLIENT, 't1')));
  });

  test('progress-photo card: only the client, only for their own photo', async () => {
    await seed(async (db) => {
      await setDoc(doc(db, 'photos', 'mine'), { clientId: CLIENT, path: 'x', sharedWithCoach: true });
      await setDoc(doc(db, 'photos', 'eves'), { clientId: EVE, path: 'y', sharedWithCoach: true });
    });
    const card = (uid, photoId) => ({
      senderId: uid,
      type: 'photo',
      payload: { photoId, path: 'shared/x.jpg', takenAt: Timestamp.now() },
      createdAt: serverTimestamp(),
    });
    await assertSucceeds(setDoc(m(CLIENT, 'p1'), card(CLIENT, 'mine')));
    await assertFails(setDoc(m(CLIENT, 'p2'), card(CLIENT, 'eves'))); // not hers
    await assertFails(setDoc(m(COACH, 'p3'), card(COACH, 'mine'))); // coach can't
  });
});

describe('summaries (AI)', () => {
  const S = `${LINK}_2026-12-05`;
  test('only the coach reads; nobody writes from the app', async () => {
    await seed((db) => setDoc(doc(db, 'summaries', S), { coachId: COACH, headline: 'Good week' }));
    await assertSucceeds(getDoc(doc(as(COACH), 'summaries', S)));
    await assertSucceeds(getDoc(doc(as(COACH), 'summaries', `${LINK}_2026-12-12`))); // not written yet
    await assertFails(getDoc(doc(as(CLIENT), 'summaries', S)));
    await assertFails(getDoc(doc(as(EVE), 'summaries', S)));
    await assertFails(setDoc(doc(as(COACH), 'summaries', S), { headline: 'fake' }));
  });
});

describe('saved workouts (rehearsal #15, #18)', () => {
  const w = (db, uid, id) => doc(db, 'library', uid, 'workouts', id);
  const day = { name: 'Push', kind: 'day', exercises: [] };
  test('only the coach saves and reads their own workouts', async () => {
    await assertSucceeds(setDoc(w(as(COACH), COACH, 'w1'), day));
    await assertSucceeds(getDoc(w(as(COACH), COACH, 'w1')));
    await assertFails(getDoc(w(as(CLIENT), COACH, 'w1'))); // clients get copies
    await assertFails(setDoc(w(as(CLIENT), CLIENT, 'w2'), day)); // not a coach
    await assertFails(setDoc(w(as(EVE), COACH, 'w3'), day)); // not yours
  });
  test('the shape is checked: a known kind, a name, a list', async () => {
    await assertFails(setDoc(w(as(COACH), COACH, 'a'), { ...day, kind: 'party' }));
    await assertFails(setDoc(w(as(COACH), COACH, 'b'), { ...day, name: '' }));
    await assertFails(setDoc(w(as(COACH), COACH, 'c'), { ...day, exercises: 'x' }));
    await assertSucceeds(setDoc(w(as(COACH), COACH, 'd'), { ...day, kind: 'warmup' }));
  });
});
