import 'package:flutter/foundation.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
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

  /// Sentinel filter value representing exercises without a group.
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

  /// Exercises filtered by [selectedGroupId].
  List<Exercise> get filteredExercises {
    if (_selectedGroupId == null) return _exercises;
    if (_selectedGroupId == ungroupedFilterId) {
      return _exercises.where((e) => e.groupId == null).toList();
    }
    return _exercises.where((e) => e.groupId == _selectedGroupId).toList();
  }

  /// Returns the latest completed session sets for [exerciseId], if any.
  List<WorkoutSet> latestSetsFor(int exerciseId) {
    return _latestSetsByExerciseId[exerciseId] ?? const [];
  }

  /// Resolves the group name for [groupId], or null if ungrouped/unknown.
  String? groupNameFor(int? groupId) {
    if (groupId == null) return null;
    for (final group in _groups) {
      if (group.id == groupId) return group.name;
    }
    return null;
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
    int? groupId,
    int? restSeconds,
    String notes = '',
  }) async {
    final created = await _exerciseRepo.createExercise(
      Exercise(
        name: name.trim(),
        groupId: groupId,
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
}
