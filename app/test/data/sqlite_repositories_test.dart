import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SqliteExerciseRepository exerciseRepo;
  late SqliteWorkoutRepository workoutRepo;

  setUp(() async {
    db = await VoimaDatabase.openInMemory(databaseFactoryFfi);
    exerciseRepo = SqliteExerciseRepository(db);
    workoutRepo = SqliteWorkoutRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('SqliteExerciseRepository', () {
    test('creates, lists, updates, and filters exercises by user group',
        () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final legs = await exerciseRepo.createGroup(
        ExerciseGroup(name: 'Legs', createdAt: now),
      );
      final arms = await exerciseRepo.createGroup(
        ExerciseGroup(name: 'Arms', createdAt: now),
      );

      final groups = await exerciseRepo.getAllGroups();
      expect(groups.map((g) => g.name).toList(), ['Arms', 'Legs']);

      await exerciseRepo.createExercise(
        Exercise(
          groupId: legs.id,
          name: 'Back Squat',
          restSeconds: 120,
          notes: 'Safety pins at level 4',
          createdAt: now,
        ),
      );
      await exerciseRepo.createExercise(
        Exercise(
          groupId: arms.id,
          name: 'Bicep Curl',
          restSeconds: 60,
          createdAt: now,
        ),
      );

      final legExercises =
          await exerciseRepo.getAllExercises(groupId: legs.id);
      expect(legExercises.length, 1);
      expect(legExercises.first.name, 'Back Squat');
      expect(legExercises.first.restSeconds, 120);
      expect(legExercises.first.notes, 'Safety pins at level 4');
    });

    test('deleting a group preserves exercises with groupId set to null',
        () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final legs = await exerciseRepo.createGroup(
        ExerciseGroup(name: 'Legs', createdAt: now),
      );
      final squat = await exerciseRepo.createExercise(
        Exercise(groupId: legs.id, name: 'Squat', createdAt: now),
      );

      await exerciseRepo.deleteGroup(legs.id!);

      final reloaded = await exerciseRepo.getExerciseById(squat.id!);
      expect(reloaded, isNotNull);
      expect(reloaded!.groupId, isNull);
    });
  });

  group('SqliteWorkoutRepository', () {
    test('saves and updates workout templates with ordered exercises',
        () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Squat', createdAt: now),
      );
      final lunge = await exerciseRepo.createExercise(
        Exercise(name: 'Lunge', createdAt: now),
      );

      final saved = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Leg Day A', createdAt: now),
        [
          TemplateExercise(
            templateId: 0,
            exerciseId: squat.id!,
            sortOrder: 0,
            targetSets: 4,
          ),
          TemplateExercise(
            templateId: 0,
            exerciseId: lunge.id!,
            sortOrder: 1,
            targetSets: 3,
          ),
        ],
      );

      final items = await workoutRepo.getTemplateExercises(saved.id!);
      expect(items.length, 2);
      expect(items[0].exerciseId, squat.id);
      expect(items[0].targetSets, 4);
      expect(items[1].exerciseId, lunge.id);
      expect(items[1].targetSets, 3);
    });

    test(
        'tracks variable sets across sessions and returns latest completed session sets',
        () async {
      final day1 = DateTime.utc(2026, 12, 10, 17, 0);
      final day2 = DateTime.utc(2026, 12, 15, 18, 0);
      final day3Active = DateTime.utc(2026, 12, 19, 12, 0);

      final bench = await exerciseRepo.createExercise(
        Exercise(name: 'Bench Press', restSeconds: 90, createdAt: day1),
      );

      // Session 1: Free Workout with 2 sets
      final s1 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Free Workout',
          startedAt: day1,
          finishedAt: day1.add(const Duration(minutes: 45)),
        ),
      );
      expect(s1.isFreeWorkout, isTrue);
      expect(s1.isCompleted, isTrue);

      await workoutRepo.addSet(WorkoutSet(
        sessionId: s1.id!,
        exerciseId: bench.id!,
        exerciseOrder: 0,
        setNumber: 1,
        reps: 10,
        weightKg: 40.0,
        performedAt: day1.add(const Duration(minutes: 5)),
      ));
      await workoutRepo.addSet(WorkoutSet(
        sessionId: s1.id!,
        exerciseId: bench.id!,
        exerciseOrder: 0,
        setNumber: 2,
        reps: 8,
        weightKg: 42.5,
        performedAt: day1.add(const Duration(minutes: 8)),
      ));

      // Session 2: Completed workout with 4 sets
      final s2 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Upper Body',
          startedAt: day2,
          finishedAt: day2.add(const Duration(minutes: 50)),
        ),
      );
      for (var setNum = 1; setNum <= 4; setNum++) {
        await workoutRepo.addSet(WorkoutSet(
          sessionId: s2.id!,
          exerciseId: bench.id!,
          exerciseOrder: 0,
          setNumber: setNum,
          reps: 8,
          weightKg: 45.0,
          performedAt: day2.add(Duration(minutes: 5 + setNum * 2)),
        ));
      }

      // Session 3: Currently active (unfinished) workout with 1 set
      final s3 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Upper Body',
          startedAt: day3Active,
        ),
      );
      expect(s3.isCompleted, isFalse);
      await workoutRepo.addSet(WorkoutSet(
        sessionId: s3.id!,
        exerciseId: bench.id!,
        exerciseOrder: 0,
        setNumber: 1,
        reps: 6,
        weightKg: 47.5,
        performedAt: day3Active.add(const Duration(minutes: 4)),
      ));

      // History should only list completed sessions, newest first
      final history = await workoutRepo.getCompletedSessions();
      expect(history.map((s) => s.id).toList(), [s2.id, s1.id]);

      // Latest completed performance for Bench Press should be Session 2 (4 sets @ 45kg)
      final latestSets =
          await workoutRepo.getLatestSessionSetsForExercise(bench.id!);
      expect(latestSets.length, 4);
      expect(latestSets.every((s) => s.sessionId == s2.id), isTrue);
      expect(latestSets.first.weightKg, 45.0);

      // Full chronological set history includes all 7 sets
      final allSets = await workoutRepo.getSetsForExercise(bench.id!);
      expect(allSets.length, 7);
    });

    test('deleting a template preserves completed workout sessions', () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final template = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Push Day', createdAt: now),
        const [],
      );
      final session = await workoutRepo.createSession(
        WorkoutSession(
          templateId: template.id,
          name: 'Push Day',
          startedAt: now,
          finishedAt: now.add(const Duration(minutes: 40)),
        ),
      );

      await workoutRepo.deleteTemplate(template.id!);

      final reloaded = await workoutRepo.getSessionById(session.id!);
      expect(reloaded, isNotNull);
      expect(reloaded!.templateId, isNull);
    });
  });
}
