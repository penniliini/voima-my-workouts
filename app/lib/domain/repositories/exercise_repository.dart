// Abstract repository contract for reading and persisting exercise groups and exercises.
// Decouples domain and UI state from the underlying storage engine.

import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';

/// Contract for managing user-defined exercise groups and exercises.
abstract class ExerciseRepository {
  Future<List<ExerciseGroup>> getAllGroups();
  Future<ExerciseGroup> createGroup(ExerciseGroup group);
  Future<void> updateGroup(ExerciseGroup group);
  Future<void> deleteGroup(int id);

  Future<List<Exercise>> getAllExercises({int? groupId});
  Future<Exercise?> getExerciseById(int id);
  Future<Exercise> createExercise(Exercise exercise);
  Future<void> updateExercise(Exercise exercise);
  Future<void> deleteExercise(int id);
}
