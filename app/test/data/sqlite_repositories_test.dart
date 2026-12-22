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
    test('supports multiple groups per exercise and preserves exercise on group delete',
        () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final legs = await exerciseRepo.createGroup(
        ExerciseGroup(name: 'Legs', createdAt: now),
      );
      final warmup = await exerciseRepo.createGroup(
        ExerciseGroup(name: 'Warm-up', createdAt: now),
      );

      final squat = await exerciseRepo.createExercise(
        Exercise(
          groupIds: [legs.id!, warmup.id!],
          name: 'Goblet Squat',
          restSeconds: 90,
          notes: 'Hold dumbbell close to chest',
          createdAt: now,
        ),
      );

      final legList = await exerciseRepo.getAllExercises(groupId: legs.id);
      final warmupList = await exerciseRepo.getAllExercises(groupId: warmup.id);
      expect(legList.map((e) => e.name), ['Goblet Squat']);
      expect(warmupList.map((e) => e.name), ['Goblet Squat']);

      // Deleting one group leaves the exercise and its other group intact.
      await exerciseRepo.deleteGroup(warmup.id!);
      final reloaded = await exerciseRepo.getExerciseById(squat.id!);
      expect(reloaded, isNotNull);
      expect(reloaded!.groupIds, [legs.id]);
    });

    test('orders exercises by most performed sessions first', () async {
      final d1 = DateTime.utc(2026, 12, 10, 10, 0);
      final d2 = DateTime.utc(2026, 12, 12, 10, 0);

      final alpha = await exerciseRepo.createExercise(
        Exercise(name: 'Ab Crunch', createdAt: d1),
      );
      final zebra = await exerciseRepo.createExercise(
        Exercise(name: 'Zercher Squat', createdAt: d1),
      );
      final mid = await exerciseRepo.createExercise(
        Exercise(name: 'Bench Press', createdAt: d1),
      );

      final s1 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Day 1',
          startedAt: d1,
          finishedAt: d1.add(const Duration(minutes: 45)),
        ),
      );
      final s2 = await workoutRepo.createSession(
        WorkoutSession(
          name: 'Day 2',
          startedAt: d2,
          finishedAt: d2.add(const Duration(minutes: 45)),
        ),
      );

      // Zercher Squat performed in 2 sessions, Bench Press in 1, Ab Crunch in 0.
      await workoutRepo.addSet(WorkoutSet(
        sessionId: s1.id!,
        exerciseId: zebra.id!,
        exerciseOrder: 0,
        setNumber: 1,
        reps: 8,
        weightKg: 60,
        performedAt: d1,
      ));
      await workoutRepo.addSet(WorkoutSet(
        sessionId: s2.id!,
        exerciseId: zebra.id!,
        exerciseOrder: 0,
        setNumber: 1,
        reps: 8,
        weightKg: 65,
        performedAt: d2,
      ));
      await workoutRepo.addSet(WorkoutSet(
        sessionId: s1.id!,
        exerciseId: mid.id!,
        exerciseOrder: 1,
        setNumber: 1,
        reps: 10,
        weightKg: 40,
        performedAt: d1,
      ));

      final ordered = await exerciseRepo.getAllExercises();
      expect(
        ordered.map((e) => e.name).toList(),
        [zebra.name, mid.name, alpha.name],
      );
    });
  });

  group('SqliteWorkoutRepository', () {
    test('keeps creation order for templates and persists drag reordering',
        () async {
      final now = DateTime.utc(2026, 12, 19, 10, 0);
      final t1 = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Zebra Legs', createdAt: now),
        const [],
      );
      final t2 = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Alpha Push', createdAt: now),
        const [],
      );
      final t3 = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Middle Pull', createdAt: now),
        const [],
      );

      // Default order is creation order, NOT alphabetical.
      final initial = await workoutRepo.getAllTemplates();
      expect(
        initial.map((t) => t.name).toList(),
        ['Zebra Legs', 'Alpha Push', 'Middle Pull'],
      );

      // Reorder: Middle Pull -> Zebra Legs -> Alpha Push.
      await workoutRepo.reorderTemplates([t3.id!, t1.id!, t2.id!]);
      final reordered = await workoutRepo.getAllTemplates();
      expect(
        reordered.map((t) => t.name).toList(),
        ['Middle Pull', 'Zebra Legs', 'Alpha Push'],
      );
    });

    test('saves template exercises in order and tracks planned vs completed sessions',
        () async {
      final day1 = DateTime.utc(2026, 12, 10, 17, 0);
      final day2 = DateTime.utc(2026, 12, 15, 18, 0);
      final plannedDay = DateTime.utc(2026, 12, 22, 17, 0);

      final bench = await exerciseRepo.createExercise(
        Exercise(name: 'Bench Press', restSeconds: 90, createdAt: day1),
      );
      final template = await workoutRepo.saveTemplate(
        WorkoutTemplate(name: 'Upper Body', createdAt: day1),
        [
          TemplateExercise(
            templateId: 0,
            exerciseId: bench.id!,
            sortOrder: 0,
            targetSets: 4,
          ),
        ],
      );

      final items = await workoutRepo.getTemplateExercises(template.id!);
      expect(items.length, 1);
      expect(items.first.targetSets, 4);

      // Scheduled (planned) session
      final planned = await workoutRepo.createSession(
        WorkoutSession(
          templateId: template.id,
          name: 'Upper Body',
          plannedFor: plannedDay,
        ),
      );
      expect(planned.isPlanned, isTrue);

      // Completed session with 3 sets
      final completed = await workoutRepo.createSession(
        WorkoutSession(
          templateId: template.id,
          name: 'Upper Body',
          startedAt: day2,
          finishedAt: day2.add(const Duration(minutes: 50)),
        ),
      );
      for (var i = 1; i <= 3; i++) {
        await workoutRepo.addSet(WorkoutSet(
          sessionId: completed.id!,
          exerciseId: bench.id!,
          exerciseOrder: 0,
          setNumber: i,
          reps: 8,
          weightKg: 45.0,
          performedAt: day2.add(Duration(minutes: i * 3)),
        ));
      }

      final plannedList = await workoutRepo.getPlannedSessions();
      expect(plannedList.map((s) => s.id), [planned.id]);

      final latest = await workoutRepo.getLatestCompletedSession();
      expect(latest?.id, completed.id);

      final latestSets =
          await workoutRepo.getLatestSessionSetsForExercise(bench.id!);
      expect(latestSets.length, 3);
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

    test('upgrades legacy v1 database so scheduled workouts with null started_at succeed',
        () async {
      // Simulate an existing v1 database with `started_at TEXT NOT NULL`
      final legacyDb = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (d, _) async {
            await d.execute('''
              CREATE TABLE exercise_groups (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE COLLATE NOCASE,
                created_at TEXT NOT NULL
              )
            ''');
            await d.execute('''
              CREATE TABLE exercises (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                group_id INTEGER REFERENCES exercise_groups(id) ON DELETE SET NULL,
                name TEXT NOT NULL COLLATE NOCASE,
                rest_seconds INTEGER,
                notes TEXT NOT NULL DEFAULT '',
                created_at TEXT NOT NULL
              )
            ''');
            await d.execute('''
              CREATE TABLE workout_templates (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                notes TEXT NOT NULL DEFAULT '',
                created_at TEXT NOT NULL
              )
            ''');
            await d.execute('''
              CREATE TABLE template_exercises (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                template_id INTEGER NOT NULL REFERENCES workout_templates(id) ON DELETE CASCADE,
                exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
                sort_order INTEGER NOT NULL,
                target_sets INTEGER NOT NULL DEFAULT 3
              )
            ''');
            await d.execute('''
              CREATE TABLE workout_sessions (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                template_id INTEGER REFERENCES workout_templates(id) ON DELETE SET NULL,
                name TEXT NOT NULL,
                started_at TEXT NOT NULL,
                finished_at TEXT,
                notes TEXT NOT NULL DEFAULT ''
              )
            ''');
            await d.execute('''
              CREATE TABLE workout_sets (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                session_id INTEGER NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
                exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
                exercise_order INTEGER NOT NULL,
                set_number INTEGER NOT NULL,
                reps INTEGER NOT NULL,
                weight_kg REAL NOT NULL,
                performed_at TEXT NOT NULL
              )
            ''');
          },
        ),
      );

      // Run v1 -> v7 upgrade explicitly
      await VoimaDatabase.upgradeForTest(legacyDb, 1, 7);

      final repo = SqliteWorkoutRepository(legacyDb);
      final exRepo = SqliteExerciseRepository(legacyDb);
      final cardioEx = await exRepo.createExercise(
        Exercise(
          name: 'Soutulaite',
          metricType: ExerciseMetricType.cardio,
          createdAt: DateTime.utc(2026, 12, 21),
        ),
      );
      expect(cardioEx.metricType, ExerciseMetricType.cardio);

      final planned = await repo.createSession(
        WorkoutSession(
          name: 'Tomorrow Legs',
          location: 'Vieras sali',
          plannedFor: DateTime.utc(2026, 12, 21),
        ),
      );
      expect(planned.id, isNotNull);
      expect(planned.startedAt, isNull);
      expect(planned.isPlanned, isTrue);
      expect(planned.location, 'Vieras sali');
      expect(await repo.getDistinctLocations(), ['Vieras sali']);

      final cardioSet = await repo.addSet(
        WorkoutSet(
          sessionId: planned.id!,
          exerciseId: cardioEx.id!,
          exerciseOrder: 0,
          setNumber: 1,
          reps: 0,
          weightKg: 0,
          durationSeconds: 900,
          distanceKm: 3.5,
          performedAt: DateTime.utc(2026, 12, 21),
        ),
      );
      final loadedSets = await repo.getSetsForSession(planned.id!);
      expect(loadedSets.single.id, cardioSet.id);
      expect(loadedSets.single.durationSeconds, 900);
      expect(loadedSets.single.distanceKm, 3.5);

      await legacyDb.close();
    });
  });
}
