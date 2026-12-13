import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/plan.dart';
import '../models/saved_workout.dart';
import '../models/text_case.dart';
import '../services/plan_service.dart';

/// The plan builder's DRAFT (L6: ChangeNotifier + Provider).
///
/// Every edit changes this local copy only and calls notifyListeners()
/// so the screen redraws. Nothing reaches Firestore until [save]: the
/// client never sees a half-built plan, and one save = one new version
/// ("changes apply from the next session", SPEC §5).
class PlanEditor extends ChangeNotifier {
  PlanEditor(this._service, this.linkId, {this.startDayId});

  final PlanService _service;
  final String linkId;
  final String? startDayId; // open on this day (✏ on a day card)

  List<PlanDay> _days = [];
  int _version = 0;
  int _selected = 0;
  bool _loading = true;
  bool _dirty = false; // unsaved changes
  bool _saving = false;

  List<PlanDay> get days => _days;
  int get version => _version;
  int get selected => _selected;
  bool get loading => _loading;
  bool get dirty => _dirty;
  bool get saving => _saving;
  PlanDay? get day => _days.isEmpty ? null : _days[_selected];

  /// Reads the saved plan once (not live: we don't want someone else's
  /// save to replace the draft while the coach is typing).
  Future<void> load() async {
    final plan = await _service.watch(linkId).first;
    _days = plan?.days ?? [];
    _version = plan?.version ?? 0;
    final i = _days.indexWhere((d) => d.id == startDayId);
    if (i != -1) _selected = i;
    _loading = false;
    notifyListeners();
  }

  void select(int i) {
    _selected = i;
    notifyListeners();
  }

  // ---------- days ----------

  void addDay(String name) {
    _days = [
      ..._days,
      PlanDay(id: _newId(), name: titleCase(name), order: _days.length + 1),
    ];
    _selected = _days.length - 1;
    _changed();
  }

  /// "From my workouts" (#18): a COPY of a saved day, with a new id, so
  /// changing it here never touches the saved one.
  void addDayFrom(SavedWorkout w) {
    _days = [
      ..._days,
      PlanDay(
        id: _newId(),
        name: titleCase(w.name),
        order: _days.length + 1,
        exercises: [...w.exercises],
        warmup: [...w.warmup],
        cooldown: [...w.cooldown],
      ),
    ];
    _selected = _days.length - 1;
    _changed();
  }

  void renameDay(int i, String name) {
    _days = [
      for (final (j, d) in _days.indexed)
        j == i ? d.copyWith(name: titleCase(name)) : d,
    ];
    _changed();
  }

  void deleteDay(int i) {
    _days = [..._days]..removeAt(i);
    // Keep the selection on a day that still exists.
    _selected = _selected.clamp(0, max(0, _days.length - 1));
    _changed();
  }

  // ---------- exercises of the selected day ----------

  void addExercise(PlanExercise e) => _setExercises([...day!.exercises, e]);

  void updateExercise(int i, PlanExercise e) =>
      _setExercises([...day!.exercises]..[i] = e);

  void removeExercise(int i) => _setExercises([...day!.exercises]..removeAt(i));

  /// Drag-and-drop: move the exercise at [from] so it ends up at [to].
  /// (onReorderItem already gives the final position.)
  void moveExercise(int from, int to) {
    final list = [...day!.exercises];
    list.insert(to, list.removeAt(from));
    _setExercises(list);
  }

  /// Superset = this exercise and the next one are done back to back.
  void toggleSuperset(int i) {
    final e = day!.exercises[i];
    updateExercise(i, e.copyWith(supersetWithNext: !e.supersetWithNext));
  }

  // ---------- warm-up / cool-down of the selected day (#15) ----------

  List<PlanExercise> section(WorkoutKind k) =>
      k == WorkoutKind.warmup ? day!.warmup : day!.cooldown;

  void setSection(WorkoutKind k, List<PlanExercise> list) {
    _days = [
      for (final (j, d) in _days.indexed)
        j != _selected
            ? d
            : k == WorkoutKind.warmup
            ? d.copyWith(warmup: list)
            : d.copyWith(cooldown: list),
    ];
    _changed();
  }

  // ---------- save ----------

  Future<void> save() async {
    _saving = true;
    notifyListeners();
    try {
      // Sessions per week = number of days (1–7: the rules' range).
      _version = await _service.save(
        linkId,
        _days,
        weeklyTarget: _days.isEmpty ? null : _days.length.clamp(1, 7),
      );
      _dirty = false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  // ---------- helpers ----------

  void _setExercises(List<PlanExercise> list) {
    // The last exercise has no "next" to superset with, so its link is
    // removed (it can be left over after a delete or a move).
    if (list.isNotEmpty && list.last.supersetWithNext) {
      list[list.length - 1] = list.last.copyWith(supersetWithNext: false);
    }
    _days = [
      for (final (j, d) in _days.indexed)
        j == _selected ? d.copyWith(exercises: list) : d,
    ];
    _changed();
  }

  void _changed() {
    // Day numbers always follow the order on screen: 1, 2, 3 …
    _days = [
      for (final (j, d) in _days.indexed)
        d.order == j + 1 ? d : d.copyWith(order: j + 1),
    ];
    _dirty = true;
    notifyListeners();
  }

  /// A random id for a new day (workouts point at it, so it must never
  /// change even if the day is renamed or moved).
  static final _rand = Random.secure();
  static String _newId() => [
    for (var i = 0; i < 12; i++)
      'abcdefghijklmnopqrstuvwxyz0123456789'[_rand.nextInt(36)],
  ].join();
}
