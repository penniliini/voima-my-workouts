import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SqliteExerciseRepository exerciseRepo;
  late SqliteWorkoutRepository workoutRepo;
  late ActiveWorkoutProvider provider;

  setUp(() async {
    db = await VoimaDatabase.openInMemory(databaseFactoryFfi);
    exerciseRepo = SqliteExerciseRepository(db);
    workoutRepo = SqliteWorkoutRepository(db);
    provider = ActiveWorkoutProvider(workoutRepository: workoutRepo);
  });

  tearDown(() async {
    await db.close();
  });

  group('ActiveWorkoutProvider', () {
    test(
        'loads planned sets empty (no prefill), rep range, and up to 2 recent completed sessions',
        () async {
      final d1 = DateTime.utc(2026, 12, 1, 17, 0);
      final d2 = DateTime.utc(2026, 12, 8, 17, 0);
      final d3 = DateTime.utc(2026, 12, 15, 17, 0);

      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Back Squat', restSeconds: 120, createdAt: d1),
      );

      // Seed 3 historical completed sessions for Back Squat
      for (final (date, kg) in [(d1, 70.0), (d2, 75.0), (d3, 80.0)]) {
        final s = await workoutRepo.createSession(
          WorkoutSession(
            name: 'Leg Day',
            startedAt: date,
            finishedAt: date.add(const Duration(minutes: 45)),
          ),
        );
        await workoutRepo.addSet(WorkoutSet(
          sessionId: s.id!,
          exerciseId: squat.id!,
          exerciseOrder: 0,
          setNumber: 1,
          reps: 8,
          weightKg: kg,
          performedAt: date,
        ));
      }

      final template = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Leg Day', createdAt: d1),
        [
          TemplateExercise(
            templateId: 0,
            exerciseId: squat.id!,
            sortOrder: 0,
            targetSets: 3,
            targetRepsMin: 8,
            targetRepsMax: 12,
          ),
        ],
      );

      final planned = await workoutRepo.createSession(
        WorkoutSession(
          templateId: template.id,
          name: template.name,
          plannedFor: DateTime.utc(2026, 12, 20),
        ),
      );

      await provider.startPlannedSession(planned);

      expect(provider.hasActiveWorkout, isTrue);
      expect(provider.exercises.length, 1);

      final block = provider.exercises.first;
      expect(block.sets.length, 3);
      // Sets must NOT be prefilled
      expect(block.sets.every((s) => s.reps == null && s.weightKg == null), isTrue);
      expect(block.targetRepsMin, 8);
      expect(block.targetRepsMax, 12);

      // Recent history must include only the 2 newest completed sessions (80kg, 75kg)
      expect(block.recentHistory.length, 2);
      expect(block.recentHistory[0].sets.first.weightKg, 80.0);
      expect(block.recentHistory[1].sets.first.weightKg, 75.0);
    });

    test(
        'logs sets, adds/removes sets, rejects future startedAt, and finishes with duration',
        () async {
      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Squat', createdAt: DateTime.utc(2026, 12, 19)),
      );
      final press = await exerciseRepo.createExercise(
        Exercise(name: 'Overhead Press', createdAt: DateTime.utc(2026, 12, 19)),
      );

      await provider.startFreeWorkout('Free Workout');
      await provider.addExercises([squat.id!, press.id!]);
      expect(provider.activeExerciseIndex, 0);

      // Log 2 sets and add 1 extra set (3 -> 4), then remove 1
      await provider.updateSet(0, 0, reps: 10, weightKg: 60.0);
      await provider.updateSet(0, 1, reps: 8, weightKg: 65.0);
      provider.addSet(0);
      expect(provider.exercises[0].sets.length, 4);
      await provider.removeSet(0, 3);
      expect(provider.exercises[0].sets.length, 3);

      // Switch to press mid-workout and mark done
      provider.selectExercise(1);
      expect(provider.activeExerciseIndex, 1);
      provider.markCurrentExerciseDone();
      expect(provider.exercises[1].isCompleted, isTrue);
      expect(provider.activeExerciseIndex, 0);

      // Reject future start time, accept past start time (35 min ago)
      final futureOk = await provider.updateStartedAt(
        DateTime.now().add(const Duration(hours: 1)),
      );
      expect(futureOk, isFalse);

      final pastOk = await provider.updateStartedAt(
        DateTime.now().subtract(const Duration(minutes: 35)),
      );
      expect(pastOk, isTrue);

      final summary = await provider.finishWorkout();
      expect(summary, isNotNull);
      expect(summary!.loggedSetCount, 2);
      expect(summary.durationMinutes, greaterThanOrEqualTo(34));
      expect(provider.hasActiveWorkout, isFalse);
    });

    test('restores an unfinished active workout after restart', () async {
      final bench = await exerciseRepo.createExercise(
        Exercise(name: 'Bench Press', createdAt: DateTime.utc(2026, 12, 19)),
      );

      await provider.startFreeWorkout('Evening Session');
      await provider.addExercises([bench.id!]);
      await provider.updateSet(0, 0, reps: 8, weightKg: 50.0);
      await provider.updateSet(0, 0, notes: 'Felt light, bar moved fast');

      // Simulate app restart with a fresh provider instance
      final restored = ActiveWorkoutProvider(workoutRepository: workoutRepo);
      await restored.restoreIfAny();

      expect(restored.hasActiveWorkout, isTrue);
      expect(restored.session!.name, 'Evening Session');
      expect(restored.exercises.length, 1);
      expect(restored.exercises.first.sets.first.reps, 8);
      expect(restored.exercises.first.sets.first.weightKg, 50.0);
      expect(
        restored.exercises.first.sets.first.notes,
        'Felt light, bar moved fast',
      );
    });

    test('supports circuit training with the same exercise repeated in one workout',
        () async {
      final squat = await exerciseRepo.createExercise(
        Exercise(name: 'Goblet Squat', createdAt: DateTime.utc(2026, 12, 20)),
      );
      final pushup = await exerciseRepo.createExercise(
        Exercise(name: 'Push-up', createdAt: DateTime.utc(2026, 12, 20)),
      );

      await provider.startFreeWorkout('Circuit');
      await provider.addExercises([squat.id!, pushup.id!, squat.id!]);

      expect(provider.exercises.length, 3);
      expect(
        provider.exercises[0].instanceId,
        isNot(provider.exercises[2].instanceId),
      );

      await provider.updateSet(0, 0, reps: 12, weightKg: 16.0);
      await provider.updateSet(1, 0, reps: 10, weightKg: 0.0);
      await provider.updateSet(2, 0, reps: 10, weightKg: 16.0);

      // Restoring keeps round 1 and round 2 of Goblet Squat as separate blocks
      final restored = ActiveWorkoutProvider(workoutRepository: workoutRepo);
      await restored.restoreIfAny();
      expect(restored.exercises.length, 3);
      expect(restored.exercises[0].exerciseId, squat.id);
      expect(restored.exercises[0].sets.first.reps, 12);
      expect(restored.exercises[2].exerciseId, squat.id);
      expect(restored.exercises[2].sets.first.reps, 10);
    });
  });
}
