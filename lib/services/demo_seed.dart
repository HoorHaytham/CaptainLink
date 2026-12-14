import '../models/app_user.dart';
import '../models/invite.dart';
import '../models/link.dart';
import '../models/plan.dart';
import '../models/user_role.dart';
import '../models/workout.dart';
import 'invite_service.dart';
import 'link_service.dart';
import 'plan_service.dart';
import 'workout_service.dart';

/// DEBUG ONLY: fills the database with demo data for testing and the demo.
/// It goes through the normal services, so the security rules apply
/// exactly as for real users (no admin keys).
///
/// Order with two accounts:
///   1. coach taps "Load demo data" → email invite for [demoClientEmail]
///   2. client taps it → accepts the invite (link created)
///   3. coach taps it again → 3-day plan + 3 past workouts
class DemoSeed {
  DemoSeed(this._invites, this._links, this._plans, this._workouts);

  final InviteService _invites;
  final LinkService _links;
  final PlanService _plans;
  final WorkoutService _workouts;

  static const demoClientEmail = 'client1@test.com';

  /// Returns a short message saying what was done.
  Future<String> run(AppUser me) =>
      me.role == UserRole.coach ? _coach(me) : _client(me);

  Future<String> _coach(AppUser me) async {
    final links = (await _links.watchForCoach(me.uid).first)
        .where((l) => l.isActive)
        .toList();

    if (links.isEmpty) {
      final open = await _invites.watchOpenForCoach(me.uid).first;
      if (open.isEmpty) {
        await _invites.create(
          Invite(
            id: '',
            coachId: me.uid,
            coachName: me.name,
            type: LinkType.inGym,
            weeklyTarget: 3,
            weekStart: DateTime.saturday,
            email: demoClientEmail,
          ),
        );
      }
      return 'Invite sent to $demoClientEmail. Log in as the client and '
          'tap "Load demo data" there, then come back here.';
    }

    var count = 0;
    for (final link in links) {
      final plan = await _plans.watch(link.id).first;
      if (plan != null) continue; // already seeded
      await _plans.save(link.id, _demoDays);
      for (var i = 0; i < 3; i++) {
        final day = _demoDays[i];
        await _workouts.create(
          Workout(
            id: '',
            linkId: link.id,
            dayId: day.id,
            dayName: day.name,
            loggedBy: me.uid,
            date: DateTime.now().subtract(Duration(days: 6 - i * 2)),
            finishedAt: DateTime.now().subtract(Duration(days: 6 - i * 2)),
            sets: [
              for (final e in day.exercises.take(2))
                for (var s = 0; s < e.sets; s++)
                  SetLog(
                    exercise: e.name,
                    weight: e.weight,
                    reps: e.repMax ?? e.reps,
                    seconds: e.seconds,
                    levelUp: e.type == ExerciseType.repRange && s == 0,
                  ),
            ],
          ),
        );
      }
      count++;
    }
    return count == 0
        ? 'Demo data is already there.'
        : 'Added a 3-day plan and 3 workouts to $count client(s).';
  }

  Future<String> _client(AppUser me) async {
    final invites = await _invites.watchOpenForEmail(me.email).first;
    for (final inv in invites) {
      await _invites.accept(inv, me.uid);
    }
    return invites.isEmpty
        ? 'No invites for ${me.email}. Ask the coach to load demo data first.'
        : 'Accepted ${invites.length} invite(s). Now tap it on the coach.';
  }

  // Library ids (ExerciseDB) so the tiles and sheets show the real GIF.
  // Wall Sit has no library match: it stays a custom exercise.
  static final _demoDays = [
    const PlanDay(
      id: 'd1',
      name: 'Push',
      order: 1,
      exercises: [
        PlanExercise(
          exerciseId: 'EIeI8Vf',
          name: 'Bench Press',
          type: ExerciseType.repRange,
          sets: 3,
          repMin: 8,
          repMax: 12,
          weight: 40,
        ),
        PlanExercise(
          exerciseId: '67n3r98',
          name: 'Shoulder Press',
          type: ExerciseType.fixedReps,
          sets: 3,
          reps: 10,
          weight: 14,
        ),
        PlanExercise(
          exerciseId: 'VBAWRPG',
          name: 'Plank',
          type: ExerciseType.time,
          sets: 2,
          seconds: 45,
        ),
      ],
    ),
    const PlanDay(
      id: 'd2',
      name: 'Pull',
      order: 2,
      exercises: [
        PlanExercise(
          exerciseId: '7F1DVzn',
          name: 'Lat Pulldown',
          type: ExerciseType.repRange,
          sets: 3,
          repMin: 10,
          repMax: 12,
          weight: 35,
        ),
        PlanExercise(
          exerciseId: 'fUBheHs',
          name: 'Seated Row',
          type: ExerciseType.repRange,
          sets: 3,
          repMin: 8,
          repMax: 12,
          weight: 30,
          supersetWithNext: true,
        ),
        PlanExercise(
          exerciseId: '3s4NnTh',
          name: 'Biceps Curl',
          type: ExerciseType.fixedReps,
          sets: 3,
          reps: 12,
          weight: 8,
        ),
      ],
    ),
    const PlanDay(
      id: 'd3',
      name: 'رجل',
      order: 3,
      exercises: [
        PlanExercise(
          exerciseId: 'qXTaZnJ',
          name: 'Squat',
          type: ExerciseType.repRange,
          sets: 4,
          repMin: 6,
          repMax: 10,
          weight: 50,
        ),
        PlanExercise(
          exerciseId: '10Z2DXU',
          name: 'Leg Press',
          type: ExerciseType.repRange,
          sets: 3,
          repMin: 10,
          repMax: 15,
          weight: 80,
        ),
        PlanExercise(
          name: 'Wall Sit',
          type: ExerciseType.time,
          sets: 2,
          seconds: 60,
        ),
      ],
    ),
  ];
}
