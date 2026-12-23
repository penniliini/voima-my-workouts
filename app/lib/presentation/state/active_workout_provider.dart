// Manages the live state of an active gym workout session (3-state focus layout).
// Persists sets immediately to SQLite and supports restoring unfinished workouts.

import 'package:flutter/foundation.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

/// Mutable draft for a single set row during an active workout (never prefilled).
class ActiveSetDraft {
  ActiveSetDraft({
    this.savedSetId,
    this.reps,
    this.weightKg,
    this.durationSeconds,
    this.distanceKm,
    this.notes = '',
  });

  int? savedSetId;
  int? reps;
  double? weightKg;
  int? durationSeconds;
  double? distanceKm;
  String notes;

  bool get hasValidEntry =>
      (reps != null && reps! > 0) ||
      (durationSeconds != null && durationSeconds! > 0);
}

/// One exercise block inside an active workout session (supports repeated exercises).
class ActiveExerciseBlock {
  ActiveExerciseBlock({
    required this.instanceId,
    required this.exerciseId,
    required this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.isCompleted = false,
    required this.sets,
    this.recentHistory = const [],
  });

  final int instanceId;
  final int exerciseId;
  int targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  bool isCompleted;
  final List<ActiveSetDraft> sets;
  final List<ExerciseSessionHistory> recentHistory;
}

/// Summary returned when a workout session is finished.
class CompletedWorkoutSummary {
  const CompletedWorkoutSummary({
    required this.sessionName,
    required this.durationMinutes,
    required this.loggedSetCount,
  });

  final String sessionName;
  final int durationMinutes;
  final int loggedSetCount;
}

class ActiveWorkoutProvider extends ChangeNotifier {
  ActiveWorkoutProvider({
    required WorkoutRepository workoutRepository,
  }) : _workoutRepo = workoutRepository;

  final WorkoutRepository _workoutRepo;

  static const int _defaultFreeSets = 3;

  WorkoutSession? _session;
  final List<ActiveExerciseBlock> _exercises = [];
  int? _activeExerciseIndex;
  int _nextInstanceId = 0;

  WorkoutSession? get session => _session;
  bool get hasActiveWorkout => _session != null;
  List<ActiveExerciseBlock> get exercises => List.unmodifiable(_exercises);
  int? get activeExerciseIndex => _activeExerciseIndex;

  ActiveExerciseBlock? get currentExercise {
    final idx = _activeExerciseIndex;
    if (idx == null || idx < 0 || idx >= _exercises.length) return null;
    return _exercises[idx];
  }

  /// Restores an unfinished workout session from SQLite if one exists.
  Future<void> restoreIfAny() async {
    final active = await _workoutRepo.getActiveSession();
    if (active == null) return;

    _session = active;
    _exercises.clear();

    final savedSets = await _workoutRepo.getSetsForSession(active.id!);
    // Group saved sets by (exerciseOrder, exerciseId) so repeated exercises in a circuit stay separate.
    final setsByOrder = <int, List<WorkoutSet>>{};
    for (final s in savedSets) {
      (setsByOrder[s.exerciseOrder] ??= []).add(s);
    }

    final restoredOrders = <int>{};
    if (active.templateId != null) {
      final templateExercises =
          await _workoutRepo.getTemplateExercises(active.templateId!);
      for (var i = 0; i < templateExercises.length; i++) {
        final te = templateExercises[i];
        final orderSets = setsByOrder[i];
        final matchingSets =
            orderSets != null && orderSets.first.exerciseId == te.exerciseId
                ? orderSets
                : const <WorkoutSet>[];
        if (matchingSets.isNotEmpty) restoredOrders.add(i);

        final drafts = _buildDrafts(matchingSets, te.targetSets);
        final recent = await _workoutRepo
            .getRecentSessionHistoryForExercise(te.exerciseId, limit: 2);
        _exercises.add(
          ActiveExerciseBlock(
            instanceId: _nextInstanceId++,
            exerciseId: te.exerciseId,
            targetSets: te.targetSets,
            targetRepsMin: te.targetRepsMin,
            targetRepsMax: te.targetRepsMax,
            sets: drafts,
            recentHistory: recent,
          ),
        );
      }
    }

    final remainingOrders = setsByOrder.keys
        .where((order) => !restoredOrders.contains(order))
        .toList()
      ..sort();

    for (final order in remainingOrders) {
      final orderSets = setsByOrder[order]!;
      final exerciseId = orderSets.first.exerciseId;
      final recent = await _workoutRepo
          .getRecentSessionHistoryForExercise(exerciseId, limit: 2);
      _exercises.add(
        ActiveExerciseBlock(
          instanceId: _nextInstanceId++,
          exerciseId: exerciseId,
          targetSets: orderSets.length,
          sets: orderSets
              .map(
                (s) => ActiveSetDraft(
                  savedSetId: s.id,
                  reps: s.reps > 0 ? s.reps : null,
                  weightKg: s.reps > 0 ? s.weightKg : null,
                  durationSeconds: s.durationSeconds,
                  distanceKm: s.distanceKm,
                  notes: s.notes,
                ),
              )
              .toList(),
          recentHistory: recent,
        ),
      );
    }

    _activeExerciseIndex = _exercises.isEmpty ? null : 0;
    notifyListeners();
  }

  /// Starts a new Free Workout immediately (no template).
  Future<void> startFreeWorkout(String name) async {
    final now = DateTime.now();
    _session = await _workoutRepo.createSession(
      WorkoutSession(
        name: name,
        startedAt: now,
      ),
    );
    _exercises.clear();
    _activeExerciseIndex = null;
    notifyListeners();
  }

  /// Starts a new workout immediately from a saved [template] without scheduling first.
  Future<void> startFromTemplate(int templateId, String templateName) async {
    final now = DateTime.now();
    final created = await _workoutRepo.createSession(
      WorkoutSession(
        templateId: templateId,
        name: templateName,
        startedAt: now,
      ),
    );
    await _loadActiveSessionExercises(created);
  }

  /// Starts an already-scheduled [planned] session by stamping `startedAt = now`.
  Future<void> startPlannedSession(WorkoutSession planned) async {
    final now = DateTime.now();
    final started = planned.copyWith(startedAt: now);
    await _workoutRepo.updateSession(started);
    await _loadActiveSessionExercises(started);
  }

  Future<void> _loadActiveSessionExercises(WorkoutSession started) async {
    _session = started;
    _exercises.clear();

    if (started.templateId != null) {
      final templateExercises =
          await _workoutRepo.getTemplateExercises(started.templateId!);
      for (final te in templateExercises) {
        final recent = await _workoutRepo
            .getRecentSessionHistoryForExercise(te.exerciseId, limit: 2);
        _exercises.add(
          ActiveExerciseBlock(
            instanceId: _nextInstanceId++,
            exerciseId: te.exerciseId,
            targetSets: te.targetSets,
            targetRepsMin: te.targetRepsMin,
            targetRepsMax: te.targetRepsMax,
            sets: List.generate(te.targetSets, (_) => ActiveSetDraft()),
            recentHistory: recent,
          ),
        );
      }
    }

    _activeExerciseIndex = _exercises.isEmpty ? null : 0;
    notifyListeners();
  }

  /// Adds one or more exercises mid-workout with empty set slots.
  Future<void> addExercises(List<int> exerciseIds) async {
    if (_session == null) return;
    final firstNewIndex = _exercises.length;
    var addedAny = false;

    for (final exerciseId in exerciseIds) {
      final recent = await _workoutRepo
          .getRecentSessionHistoryForExercise(exerciseId, limit: 2);
      _exercises.add(
        ActiveExerciseBlock(
          instanceId: _nextInstanceId++,
          exerciseId: exerciseId,
          targetSets: _defaultFreeSets,
          sets: List.generate(_defaultFreeSets, (_) => ActiveSetDraft()),
          recentHistory: recent,
        ),
      );
      addedAny = true;
    }

    if (addedAny && _activeExerciseIndex == null) {
      _activeExerciseIndex = firstNewIndex;
    }
    notifyListeners();
  }

  /// Switches focus to the exercise at [index] (re-opens if previously completed).
  void selectExercise(int index) {
    if (index < 0 || index >= _exercises.length) return;
    _exercises[index].isCompleted = false;
    _activeExerciseIndex = index;
    notifyListeners();
  }

  /// Reorders two exercises inside the active workout list.
  void reorderExercise(int oldIndex, int newIndex) {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= _exercises.length ||
        newIndex < 0 ||
        newIndex >= _exercises.length) {
      return;
    }
    final activeBlock = currentExercise;
    final moved = _exercises.removeAt(oldIndex);
    _exercises.insert(newIndex, moved);
    if (activeBlock != null) {
      _activeExerciseIndex = _exercises.indexOf(activeBlock);
    }
    notifyListeners();
  }

  /// Appends an empty extra set row to the exercise at [exerciseIndex].
  void addSet(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _exercises.length) return;
    _exercises[exerciseIndex].sets.add(ActiveSetDraft());
    _exercises[exerciseIndex].targetSets = _exercises[exerciseIndex].sets.length;
    notifyListeners();
  }

  /// Removes a set row and deletes its persisted SQLite row if already saved.
  Future<void> removeSet(int exerciseIndex, int setIndex) async {
    if (exerciseIndex < 0 || exerciseIndex >= _exercises.length) return;
    final block = _exercises[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;

    final removed = block.sets.removeAt(setIndex);
    block.targetSets = block.sets.length;
    if (removed.savedSetId != null) {
      await _workoutRepo.deleteSet(removed.savedSetId!);
    }
    notifyListeners();
  }

  /// Updates strength or cardio fields on a set row and immediately persists valid entries.
  Future<void> updateSet(
    int exerciseIndex,
    int setIndex, {
    int? reps,
    double? weightKg,
    int? durationSeconds,
    double? distanceKm,
    bool isCardio = false,
    String? notes,
  }) async {
    final activeSession = _session;
    if (activeSession == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= _exercises.length) return;
    final block = _exercises[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;

    final draft = block.sets[setIndex];
    if (notes != null) {
      draft.notes = notes.trim();
    } else if (isCardio) {
      draft.reps = null;
      draft.weightKg = null;
      draft.durationSeconds = durationSeconds;
      draft.distanceKm = distanceKm;
    } else {
      draft.durationSeconds = null;
      draft.distanceKm = null;
      draft.reps = reps;
      draft.weightKg = weightKg;
    }

    if (draft.hasValidEntry) {
      final weight = draft.weightKg ?? 0.0;
      final savedReps = draft.reps ?? 0;
      if (draft.savedSetId == null) {
        final saved = await _workoutRepo.addSet(
          WorkoutSet(
            sessionId: activeSession.id!,
            exerciseId: block.exerciseId,
            exerciseOrder: exerciseIndex,
            setNumber: setIndex + 1,
            reps: savedReps,
            weightKg: weight,
            durationSeconds: draft.durationSeconds,
            distanceKm: draft.distanceKm,
            performedAt: DateTime.now(),
            notes: draft.notes,
          ),
        );
        draft.savedSetId = saved.id;
      } else {
        await _workoutRepo.updateSet(
          WorkoutSet(
            id: draft.savedSetId,
            sessionId: activeSession.id!,
            exerciseId: block.exerciseId,
            exerciseOrder: exerciseIndex,
            setNumber: setIndex + 1,
            reps: savedReps,
            weightKg: weight,
            durationSeconds: draft.durationSeconds,
            distanceKm: draft.distanceKm,
            performedAt: DateTime.now(),
            notes: draft.notes,
          ),
        );
      }
    } else if (draft.savedSetId != null) {
      await _workoutRepo.deleteSet(draft.savedSetId!);
      draft.savedSetId = null;
    }

    notifyListeners();
  }

  /// Marks the currently active exercise done and moves focus to the next incomplete one.
  void markCurrentExerciseDone() {
    final idx = _activeExerciseIndex;
    if (idx == null || idx < 0 || idx >= _exercises.length) return;
    _exercises[idx].isCompleted = true;

    final nextIndex = _exercises.indexWhere((e) => !e.isCompleted);
    _activeExerciseIndex = nextIndex == -1 ? null : nextIndex;
    notifyListeners();
  }

  /// Updates `startedAt` to a past or current timestamp. Returns false if in the future.
  Future<bool> updateStartedAt(DateTime newStartedAt) async {
    final activeSession = _session;
    if (activeSession == null) return false;
    if (newStartedAt.isAfter(DateTime.now())) return false;

    final updated = activeSession.copyWith(startedAt: newStartedAt);
    await _workoutRepo.updateSession(updated);
    _session = updated;
    notifyListeners();
    return true;
  }

  /// Updates the active session's optional workout location.
  Future<void> updateLocation(String location) async {
    final activeSession = _session;
    if (activeSession == null) return;
    final trimmed = location.trim();
    final safeLocation = trimmed.length > WorkoutSession.maxLocationLength
        ? trimmed.substring(0, WorkoutSession.maxLocationLength)
        : trimmed;
    final updated = activeSession.copyWith(location: safeLocation);
    await _workoutRepo.updateSession(updated);
    _session = updated;
    notifyListeners();
  }

  /// Renames the active workout session (ignores empty names).
  Future<void> updateName(String name) async {
    final activeSession = _session;
    final trimmed = name.trim();
    if (activeSession == null || trimmed.isEmpty) return;
    final updated = activeSession.copyWith(name: trimmed);
    await _workoutRepo.updateSession(updated);
    _session = updated;
    notifyListeners();
  }

  /// Finishes the workout, stamps `finishedAt = now`, and returns a summary.
  Future<CompletedWorkoutSummary?> finishWorkout() async {
    final activeSession = _session;
    if (activeSession == null) return null;

    final finishedAt = DateTime.now();
    final startedAt = activeSession.startedAt ?? finishedAt;
    final completed = activeSession.copyWith(
      startedAt: startedAt,
      finishedAt: finishedAt,
    );
    await _workoutRepo.updateSession(completed);

    final loggedSets = _exercises.fold<int>(
      0,
      (sum, ex) => sum + ex.sets.where((s) => s.savedSetId != null).length,
    );
    final summary = CompletedWorkoutSummary(
      sessionName: completed.name,
      durationMinutes:
          WorkoutFormatters.durationInMinutes(startedAt, finishedAt),
      loggedSetCount: loggedSets,
    );

    _session = null;
    _exercises.clear();
    _activeExerciseIndex = null;
    notifyListeners();
    return summary;
  }

  /// Discards the active workout and deletes its database record.
  Future<void> discardWorkout() async {
    final activeSession = _session;
    if (activeSession?.id != null) {
      await _workoutRepo.deleteSession(activeSession!.id!);
    }
    _session = null;
    _exercises.clear();
    _activeExerciseIndex = null;
    notifyListeners();
  }

  List<ActiveSetDraft> _buildDrafts(
    List<WorkoutSet> existingSets,
    int targetSets,
  ) {
    final drafts = existingSets
        .map(
          (s) => ActiveSetDraft(
            savedSetId: s.id,
            reps: s.reps > 0 ? s.reps : null,
            weightKg: s.reps > 0 ? s.weightKg : null,
            durationSeconds: s.durationSeconds,
            distanceKm: s.distanceKm,
            notes: s.notes,
          ),
        )
        .toList();
    while (drafts.length < targetSets) {
      drafts.add(ActiveSetDraft());
    }
    return drafts;
  }
}
