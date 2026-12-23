import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/presentation/state/workout_provider.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SqliteExerciseRepository exerciseRepo;
  late SqliteWorkoutRepository workoutRepo;
  late WorkoutProvider provider;

  setUp(() async {
    db = await VoimaDatabase.openInMemory(databaseFactoryFfi);
    exerciseRepo = SqliteExerciseRepository(db);
    workoutRepo = SqliteWorkoutRepository(db);
    provider = WorkoutProvider(
      workoutRepository: workoutRepo,
    );
    await provider.loadAll();
  });

  tearDown(() async {
    await db.close();
  });

  group('WorkoutProvider', () {
    test('saves templates with exercises, reorders them, and deletes cleanly',
        () async {
      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Squat', createdAt: DateTime.utc(2026, 12, 19)),
      );

      final first = await provider.saveTemplate(
        name: 'Leg Day',
        exercises: [
          TemplateExercise(
            templateId: 0,
            exerciseId: squat.id!,
            sortOrder: 0,
            targetSets: 4,
          ),
        ],
      );
      final second = await provider.saveTemplate(
        name: 'Upper Body',
        exercises: const [],
      );

      expect(provider.templates.map((t) => t.name), ['Leg Day', 'Upper Body']);
      expect(provider.exercisesForTemplate(first.id!).first.targetSets, 4);

      // Reorder: move index 1 (Upper Body) to index 0
      await provider.reorderTemplates(1, 0);
      expect(provider.templates.map((t) => t.name), ['Upper Body', 'Leg Day']);

      // Reload from DB to confirm persistence
      await provider.loadAll();
      expect(provider.templates.map((t) => t.name), ['Upper Body', 'Leg Day']);

      await provider.deleteTemplate(second.id!);
      expect(provider.templates.map((t) => t.name), ['Leg Day']);
    });

    test(
        'filters completed history, edits past sets/timestamps, and rejects future timestamps',
        () async {
      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Back Squat', createdAt: DateTime.utc(2026, 12, 1)),
      );
      final day1 = DateTime.now().subtract(const Duration(days: 3));
      final day2 = DateTime.now().subtract(const Duration(days: 1));

      final s1 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Leg Day A',
          location: 'Kotisali',
          startedAt: day1,
          finishedAt: day1.add(const Duration(minutes: 50)),
        ),
      );
      final s2 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Upper Body',
          location: 'Vieras sali',
          startedAt: day2,
          finishedAt: day2.add(const Duration(minutes: 40)),
        ),
      );

      final savedSet = await workoutRepo.addSet(
        WorkoutSet(
          sessionId: s1.id!,
          exerciseId: squat.id!,
          exerciseOrder: 0,
          setNumber: 1,
          reps: 8,
          weightKg: 70.0,
          performedAt: day1,
        ),
      );

      await provider.loadAll();
      expect(provider.completedSessions.map((s) => s.id), [s2.id, s1.id]);
      expect(provider.locations, ['Kotisali', 'Vieras sali']);
      expect(
        provider.filterCompletedSessions('leg').map((s) => s.name),
        ['Leg Day A'],
      );
      expect(
        provider.filterCompletedSessions('vieras').map((s) => s.name),
        ['Upper Body'],
      );
      expect(
        provider
            .filterCompletedSessions(WorkoutFormatters.formatDate(day2))
            .map((s) => s.name),
        ['Upper Body'],
      );

      // Update location and name on a completed session
      await provider.updateSessionLocation(s1, 'Koti');
      expect(provider.completedSessionById(s1.id!)!.location, 'Koti');
      expect(provider.locations, ['Koti', 'Vieras sali']);

      await provider.updateSessionName(
        provider.completedSessionById(s1.id!)!,
        'Jalat',
      );
      expect(provider.completedSessionById(s1.id!)!.name, 'Jalat');

      // Reject future timestamp, accept past timestamp preserving 50 min duration
      final futureOk = await provider.updateSessionStartTime(
        s1,
        DateTime.now().add(const Duration(hours: 2)),
      );
      expect(futureOk, isFalse);

      final earlier = day1.subtract(const Duration(hours: 2));
      final pastOk = await provider.updateSessionStartTime(s1, earlier);
      expect(pastOk, isTrue);
      final updatedS1 = provider.completedSessionById(s1.id!)!;
      expect(
        updatedS1.finishedAt!.difference(updatedS1.startedAt!).inMinutes,
        50,
      );

      // Edit logged set and delete completed session
      await provider.updateLoggedSet(
        savedSet.copyWith(reps: 10, weightKg: 72.5),
      );
      final setsAfterEdit = await provider.getSetsForSession(s1.id!);
      expect(setsAfterEdit.first.reps, 10);
      expect(setsAfterEdit.first.weightKg, 72.5);

      await provider.deleteCompletedSession(s2.id!);
      expect(provider.completedSessions.map((s) => s.id), [s1.id]);

      // Save completed session as a reusable workout template
      final setsForS1 = await provider.getSetsForSession(s1.id!);
      final savedTemplate = await provider.saveSessionAsTemplate(
        name: 'Jalat pohja',
        sets: setsForS1,
      );
      expect(savedTemplate, isNotNull);
      expect(savedTemplate!.name, 'Jalat pohja');
      final templateItems = provider.exercisesForTemplate(savedTemplate.id!);
      expect(templateItems.length, 1);
      expect(templateItems.first.exerciseId, squat.id);
      expect(templateItems.first.targetSets, 1);
    });
  });
}
