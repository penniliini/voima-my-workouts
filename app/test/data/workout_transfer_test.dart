import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/data/transfer/workout_transfer_service.dart';
import 'package:voima/domain/logic/voima_csv_codec.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';

void main() {
  sqfliteFfiInit();

  group('VoimaCsvCodec', () {
    test('round-trips rows with Finnish characters, commas in notes, and decimal weights',
        () {
      const original = [
        VoimaCsvRow(
          date: '2026-12-19',
          time: '18:15',
          workoutName: 'Jalkapäivä A',
          exerciseName: 'Takakyykky',
          groups: ['Jalat', 'Alkulämppä'],
          setNumber: 1,
          reps: 8,
          weightKg: 62.5,
          restSeconds: 150,
          notes: 'Kevyt, selkä ok',
        ),
      ];

      final encoded = VoimaCsvCodec.encode(original);
      expect(encoded.startsWith('\uFEFF'), isTrue);

      final parsed = VoimaCsvCodec.decode(encoded);
      expect(parsed.skippedCount, 0);
      expect(parsed.rows.length, 1);

      final row = parsed.rows.first;
      expect(row.workoutName, 'Jalkapäivä A');
      expect(row.exerciseName, 'Takakyykky');
      expect(row.groups, ['Jalat', 'Alkulämppä']);
      expect(row.reps, 8);
      expect(row.weightKg, 62.5);
      expect(row.restSeconds, 150);
      expect(row.notes, 'Kevyt, selkä ok');
    });

    test('parses semicolon-delimited Finnish Excel CSV with decimal commas', () {
      const finnishCsv =
          'date;time;workout_name;exercise;groups;set_number;reps;weight_kg;rest_seconds;notes\n'
          '16.2.2024;17:00;Treeni;Penkkipunnerrus;Yläkroppa;1;8;42,5;180;KP\n'
          'bad-date;;Treeni;Penkkipunnerrus;;2;8;40;;\n';

      final parsed = VoimaCsvCodec.decode(finnishCsv);
      expect(parsed.rows.length, 1);
      expect(parsed.skippedCount, 1);
      expect(parsed.rows.first.weightKg, 42.5);
      expect(parsed.rows.first.toDateTime(), DateTime(2024, 2, 16, 17, 0));
    });
  });

  group('WorkoutTransferService', () {
    test('exports from one DB, imports cleanly into a fresh DB, and skips duplicates',
        () async {
      final db1 = await VoimaDatabase.openInMemory(databaseFactoryFfi);
      final exRepo1 = SqliteExerciseRepository(db1);
      final woRepo1 = SqliteWorkoutRepository(db1);
      final transfer1 = WorkoutTransferService(
        exerciseRepository: exRepo1,
        workoutRepository: woRepo1,
      );

      final legs = await exRepo1.createGroup(
        ExerciseGroup(name: 'Jalat', createdAt: DateTime.utc(2026, 12, 1)),
      );
      final squat = await exRepo1.createExercise(
        Exercise(
          name: 'Takakyykky',
          groupIds: [legs.id!],
          restSeconds: 180,
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );
      final rowing = await exRepo1.createExercise(
        Exercise(
          name: 'Soutulaite',
          metricType: ExerciseMetricType.cardio,
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );
      final started = DateTime(2026, 12, 19, 18, 0);
      final session = await woRepo1.createSession(
        WorkoutSession(
          name: 'Jalkapäivä',
          location: 'Vieras sali',
          startedAt: started,
          finishedAt: started.add(const Duration(minutes: 50)),
        ),
      );
      await woRepo1.addSet(
        WorkoutSet(
          sessionId: session.id!,
          exerciseId: squat.id!,
          exerciseOrder: 0,
          setNumber: 1,
          reps: 8,
          weightKg: 60.0,
          performedAt: started,
          notes: 'Hyvä sarja',
        ),
      );
      await woRepo1.addSet(
        WorkoutSet(
          sessionId: session.id!,
          exerciseId: rowing.id!,
          exerciseOrder: 1,
          setNumber: 1,
          reps: 0,
          weightKg: 0,
          durationSeconds: 600,
          distanceKm: 2.5,
          performedAt: started,
          notes: 'Alkulämpö',
        ),
      );

      final csv = await transfer1.exportCompletedToCsv();
      expect(csv, isNotNull);

      // Import into a brand-new empty DB
      final db2 = await VoimaDatabase.openInMemory(databaseFactoryFfi);
      final exRepo2 = SqliteExerciseRepository(db2);
      final woRepo2 = SqliteWorkoutRepository(db2);
      final transfer2 = WorkoutTransferService(
        exerciseRepository: exRepo2,
        workoutRepository: woRepo2,
      );

      final summary1 = await transfer2.importFromCsv(csv!);
      expect(summary1.sessionsImported, 1);
      expect(summary1.setsImported, 2);
      expect(summary1.rowsSkipped, 0);

      final importedExercises = await exRepo2.getAllExercises();
      expect(importedExercises.map((e) => e.name), containsAll(['Takakyykky', 'Soutulaite']));
      final importedRowing =
          importedExercises.firstWhere((e) => e.name == 'Soutulaite');
      expect(importedRowing.metricType, ExerciseMetricType.cardio);
      final importedGroups = await exRepo2.getAllGroups();
      expect(importedGroups.map((g) => g.name), ['Jalat']);
      final importedSessions = await woRepo2.getCompletedSessions();
      expect(importedSessions.single.location, 'Vieras sali');
      final importedSets =
          await woRepo2.getSetsForSession(importedSessions.single.id!);
      final importedRowingSet =
          importedSets.firstWhere((s) => s.exerciseId == importedRowing.id);
      expect(importedRowingSet.durationSeconds, 600);
      expect(importedRowingSet.distanceKm, 2.5);

      // Re-importing the exact same CSV skips duplicates
      final summary2 = await transfer2.importFromCsv(csv);
      expect(summary2.sessionsImported, 0);
      expect(summary2.setsImported, 0);
      expect(summary2.rowsSkipped, 2);

      await db1.close();
      await db2.close();
    });

    test(
        'exports programs to CSV, auto-detects on import into fresh DB, preserves circuits, and skips duplicates',
        () async {
      final db1 = await VoimaDatabase.openInMemory(databaseFactoryFfi);
      final exRepo1 = SqliteExerciseRepository(db1);
      final woRepo1 = SqliteWorkoutRepository(db1);
      final transfer1 = WorkoutTransferService(
        exerciseRepository: exRepo1,
        workoutRepository: woRepo1,
      );

      final legs = await exRepo1.createGroup(
        ExerciseGroup(name: 'Jalat', createdAt: DateTime.utc(2026, 12, 1)),
      );
      final cardio = await exRepo1.createGroup(
        ExerciseGroup(name: 'Kardio', createdAt: DateTime.utc(2026, 12, 1)),
      );
      final squat = await exRepo1.createExercise(
        Exercise(
          name: 'Takakyykky',
          groupIds: [legs.id!],
          restSeconds: 150,
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );
      final rowing = await exRepo1.createExercise(
        Exercise(
          name: 'Soutulaite',
          metricType: ExerciseMetricType.cardio,
          groupIds: [cardio.id!],
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );

      await woRepo1.saveTemplate(
        WorkoutTemplate(
          name: 'Kuntopiiri A',
          notes: '2 kierrosta soutua',
          createdAt: DateTime.utc(2026, 12, 23),
        ),
        [
          TemplateExercise(
            templateId: 0,
            exerciseId: rowing.id!,
            sortOrder: 0,
            targetSets: 1,
          ),
          TemplateExercise(
            templateId: 0,
            exerciseId: squat.id!,
            sortOrder: 1,
            targetSets: 3,
            targetRepsMin: 8,
            targetRepsMax: 12,
          ),
          TemplateExercise(
            templateId: 0,
            exerciseId: rowing.id!,
            sortOrder: 2,
            targetSets: 1,
          ),
        ],
      );

      final csv = await transfer1.exportProgramsToCsv();
      expect(csv, isNotNull);
      expect(VoimaCsvCodec.isProgramsCsv(csv!), isTrue);

      final db2 = await VoimaDatabase.openInMemory(databaseFactoryFfi);
      final exRepo2 = SqliteExerciseRepository(db2);
      final woRepo2 = SqliteWorkoutRepository(db2);
      final transfer2 = WorkoutTransferService(
        exerciseRepository: exRepo2,
        workoutRepository: woRepo2,
      );

      final result1 = await transfer2.importAutoCsv(csv);
      expect(result1.isPrograms, isTrue);
      expect(result1.programSummary!.programsImported, 1);
      expect(result1.programSummary!.exercisesLinked, 3);
      expect(result1.programSummary!.rowsSkipped, 0);

      final templates = await woRepo2.getAllTemplates();
      expect(templates.single.name, 'Kuntopiiri A');
      final items = await woRepo2.getTemplateExercises(templates.single.id!);
      expect(items.length, 3);
      expect(items[0].exerciseId, items[2].exerciseId); // circuit repeat kept
      expect(items[1].targetRepsMin, 8);
      expect(items[1].targetRepsMax, 12);

      // Re-importing the same CSV skips duplicate program name
      final result2 = await transfer2.importAutoCsv(csv);
      expect(result2.programSummary!.programsImported, 0);
      expect(result2.programSummary!.rowsSkipped, 3);

      await db1.close();
      await db2.close();
    });
  });
}
