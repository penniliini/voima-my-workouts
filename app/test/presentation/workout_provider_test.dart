import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/presentation/state/workout_provider.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SqliteExerciseRepository exerciseRepo;
  late WorkoutProvider provider;

  setUp(() async {
    db = await VoimaDatabase.openInMemory(databaseFactoryFfi);
    exerciseRepo = SqliteExerciseRepository(db);
    provider = WorkoutProvider(
      workoutRepository: SqliteWorkoutRepository(db),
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
  });
}
