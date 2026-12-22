// Manages reactive state for user-defined exercise groups, exercises,
// group filtering, and latest-performance lookups.

import 'package:flutter/foundation.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

/// Reactive state holder for user-defined exercise groups and exercises.
class ExerciseProvider extends ChangeNotifier {
  ExerciseProvider({
    required ExerciseRepository exerciseRepository,
    required WorkoutRepository workoutRepository,
  })  : _exerciseRepo = exerciseRepository,
        _workoutRepo = workoutRepository;

  final ExerciseRepository _exerciseRepo;
  final WorkoutRepository _workoutRepo;

  /// Sentinel filter value representing exercises without any group.
  static const int ungroupedFilterId = -1;

  List<ExerciseGroup> _groups = const [];
  List<Exercise> _exercises = const [];
  Map<int, List<WorkoutSet>> _latestSetsByExerciseId = const {};
  int? _selectedGroupId;
  bool _isLoading = false;

  List<ExerciseGroup> get groups => _groups;
  List<Exercise> get allExercises => _exercises;
  int? get selectedGroupId => _selectedGroupId;
  bool get isLoading => _isLoading;

  /// Exercises filtered by [selectedGroupId], preserving frequency-first order.
  List<Exercise> get filteredExercises => filterByGroup(_selectedGroupId);

  /// Pure helper to filter loaded exercises by group and optional case-insensitive name query.
  List<Exercise> filterExercises({int? groupId, String query = ''}) {
    final byGroup = filterByGroup(groupId);
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return byGroup;
    return byGroup
        .where((e) => e.name.toLowerCase().contains(normalized))
        .toList();
  }

  /// Pure helper to filter loaded exercises by a specific group filter value.
  List<Exercise> filterByGroup(int? groupId) {
    if (groupId == null) return _exercises;
    if (groupId == ungroupedFilterId) {
      return _exercises.where((e) => e.groupIds.isEmpty).toList();
    }
    return _exercises.where((e) => e.groupIds.contains(groupId)).toList();
  }

  /// Resolves an [Exercise] by its database id, or null if not found.
  Exercise? exerciseById(int id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  /// Returns the latest completed session sets for [exerciseId], if any.
  List<WorkoutSet> latestSetsFor(int exerciseId) {
    return _latestSetsByExerciseId[exerciseId] ?? const [];
  }

  /// Resolves all group names assigned to [groupIds].
  List<String> groupNamesFor(List<int> groupIds) {
    if (groupIds.isEmpty) return const [];
    final idSet = groupIds.toSet();
    return _groups
        .where((g) => g.id != null && idSet.contains(g.id))
        .map((g) => g.name)
        .toList();
  }

  /// Case-insensitive duplicate check for group names.
  bool hasGroupWithName(String name, {int? excludeId}) {
    final normalized = name.trim().toLowerCase();
    return _groups.any(
      (g) => g.id != excludeId && g.name.trim().toLowerCase() == normalized,
    );
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _groups = await _exerciseRepo.getAllGroups();
    _exercises = await _exerciseRepo.getAllExercises();

    final latestMap = <int, List<WorkoutSet>>{};
    for (final exercise in _exercises) {
      final id = exercise.id;
      if (id != null) {
        latestMap[id] =
            await _workoutRepo.getLatestSessionSetsForExercise(id);
      }
    }
    _latestSetsByExerciseId = latestMap;

    // Reset filter if the previously selected group was deleted.
    if (_selectedGroupId != null &&
        _selectedGroupId != ungroupedFilterId &&
        !_groups.any((g) => g.id == _selectedGroupId)) {
      _selectedGroupId = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  void selectGroup(int? groupId) {
    if (_selectedGroupId == groupId) return;
    _selectedGroupId = groupId;
    notifyListeners();
  }

  Future<ExerciseGroup> createGroup(String name) async {
    final created = await _exerciseRepo.createGroup(
      ExerciseGroup(name: name.trim(), createdAt: DateTime.now()),
    );
    await loadAll();
    return created;
  }

  Future<void> renameGroup(ExerciseGroup group, String newName) async {
    await _exerciseRepo.updateGroup(group.copyWith(name: newName.trim()));
    await loadAll();
  }

  Future<void> deleteGroup(int groupId) async {
    await _exerciseRepo.deleteGroup(groupId);
    await loadAll();
  }

  Future<Exercise> createExercise({
    required String name,
    List<int> groupIds = const [],
    ExerciseMetricType metricType = ExerciseMetricType.strength,
    int? restSeconds,
    String notes = '',
  }) async {
    final created = await _exerciseRepo.createExercise(
      Exercise(
        name: name.trim(),
        groupIds: groupIds,
        metricType: metricType,
        restSeconds: restSeconds,
        notes: notes.trim(),
        createdAt: DateTime.now(),
      ),
    );
    await loadAll();
    return created;
  }

  Future<void> updateExercise(Exercise exercise) async {
    await _exerciseRepo.updateExercise(exercise);
    await loadAll();
  }

  Future<void> deleteExercise(int exerciseId) async {
    await _exerciseRepo.deleteExercise(exerciseId);
    await loadAll();
  }

  Future<List<WorkoutSet>> getExerciseHistory(int exerciseId) {
    return _workoutRepo.getSetsForExercise(exerciseId);
  }

  Future<List<ExerciseSessionHistory>> getExerciseSessionHistory(
    int exerciseId, {
    int limit = 100,
  }) {
    return _workoutRepo.getRecentSessionHistoryForExercise(
      exerciseId,
      limit: limit,
    );
  }
}
