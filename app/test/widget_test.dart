import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';
import 'package:voima/domain/repositories/workout_repository.dart';
import 'package:voima/main.dart';

class _InMemoryExerciseRepo implements ExerciseRepository {
  @override
  Future<List<ExerciseGroup>> getAllGroups() async => const [];
  @override
  Future<ExerciseGroup> createGroup(ExerciseGroup group) async =>
      group.copyWith(id: 1);
  @override
  Future<void> updateGroup(ExerciseGroup group) async {}
  @override
  Future<void> deleteGroup(int id) async {}
  @override
  Future<List<Exercise>> getAllExercises({int? groupId}) async => const [];
  @override
  Future<Exercise?> getExerciseById(int id) async => null;
  @override
  Future<Exercise> createExercise(Exercise exercise) async =>
      exercise.copyWith(id: 1);
  @override
  Future<void> updateExercise(Exercise exercise) async {}
  @override
  Future<void> deleteExercise(int id) async {}
}

class _InMemoryWorkoutRepo implements WorkoutRepository {
  @override
  Future<List<WorkoutTemplate>> getAllTemplates() async => const [];
  @override
  Future<List<TemplateExercise>> getTemplateExercises(int templateId) async =>
      const [];
  @override
  Future<WorkoutTemplate> saveTemplate(
    WorkoutTemplate template,
    List<TemplateExercise> exercises,
  ) async =>
      template.copyWith(id: 1);
  @override
  Future<void> reorderTemplates(List<int> orderedTemplateIds) async {}
  @override
  Future<void> deleteTemplate(int id) async {}
  @override
  Future<List<WorkoutSession>> getPlannedSessions() async => const [];
  @override
  Future<WorkoutSession?> getActiveSession() async => null;
  @override
  Future<List<WorkoutSession>> getCompletedSessions() async => const [];
  @override
  Future<WorkoutSession?> getLatestCompletedSession() async => null;
  @override
  Future<WorkoutSession?> getSessionById(int id) async => null;
  @override
  Future<WorkoutSession> createSession(WorkoutSession session) async =>
      session.copyWith(id: 1);
  @override
  Future<void> updateSession(WorkoutSession session) async {}
  @override
  Future<void> deleteSession(int id) async {}
  @override
  Future<List<String>> getDistinctLocations() async => const [];
  @override
  Future<List<WorkoutSet>> getSetsForSession(int sessionId) async => const [];
  @override
  Future<WorkoutSet> addSet(WorkoutSet set) async => set.copyWith(id: 1);
  @override
  Future<void> updateSet(WorkoutSet set) async {}
  @override
  Future<void> deleteSet(int id) async {}
  @override
  Future<List<WorkoutSet>> getSetsForExercise(int exerciseId) async => const [];
  @override
  Future<List<WorkoutSet>> getLatestSessionSetsForExercise(
    int exerciseId,
  ) async =>
      const [];
  @override
  Future<List<ExerciseSessionHistory>> getRecentSessionHistoryForExercise(
    int exerciseId, {
    int limit = 2,
  }) async =>
      const [];
}

void main() {
  group('AppShell navigation and localization', () {
    testWidgets('renders all 4 tabs and switches screens in English',
        (tester) async {
      await tester.pumpWidget(
        VoimaApp(
          exerciseRepository: _InMemoryExerciseRepo(),
          workoutRepository: _InMemoryWorkoutRepo(),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      // Default tab: Workouts
      expect(find.text('Workouts'), findsWidgets);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Templates'), findsOneWidget);
      expect(find.text('Exercises'), findsWidgets);

      // Switch to History tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(
        find.text('Completed workouts will appear here with date and time.'),
        findsOneWidget,
      );

      // Switch to Templates tab
      await tester.tap(find.text('Templates'));
      await tester.pumpAndSettle();
      expect(find.text('Add new program'), findsOneWidget);

      // Switch to Exercises tab
      await tester.tap(find.text('Exercises').last);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Add exercises and assign them to your own groups to get started.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders localized Finnish labels via .arb', (tester) async {
      await tester.pumpWidget(
        VoimaApp(
          exerciseRepository: _InMemoryExerciseRepo(),
          workoutRepository: _InMemoryWorkoutRepo(),
          locale: const Locale('fi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Treenit'), findsWidgets);
      expect(find.text('Historia'), findsOneWidget);
      expect(find.text('Treenipohjat'), findsWidgets);
      expect(find.text('Liikkeet'), findsWidgets);
    });
  });
}
