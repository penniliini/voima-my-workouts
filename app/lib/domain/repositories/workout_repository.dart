import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';

/// Contract for managing workout templates, sessions, sets, and exercise history.
abstract class WorkoutRepository {
  Future<List<WorkoutTemplate>> getAllTemplates();
  Future<List<TemplateExercise>> getTemplateExercises(int templateId);
  Future<WorkoutTemplate> saveTemplate(
    WorkoutTemplate template,
    List<TemplateExercise> exercises,
  );
  Future<void> deleteTemplate(int id);

  Future<List<WorkoutSession>> getCompletedSessions();
  Future<WorkoutSession?> getSessionById(int id);
  Future<WorkoutSession> createSession(WorkoutSession session);
  Future<void> updateSession(WorkoutSession session);
  Future<void> deleteSession(int id);

  Future<List<WorkoutSet>> getSetsForSession(int sessionId);
  Future<WorkoutSet> addSet(WorkoutSet set);
  Future<void> updateSet(WorkoutSet set);
  Future<void> deleteSet(int id);

  /// Returns all sets recorded for [exerciseId] in chronological order.
  Future<List<WorkoutSet>> getSetsForExercise(int exerciseId);

  /// Returns all sets from the single most recent session containing [exerciseId].
  Future<List<WorkoutSet>> getLatestSessionSetsForExercise(int exerciseId);
}
