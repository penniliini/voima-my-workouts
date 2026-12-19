import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/presentation/state/exercise_provider.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late ExerciseProvider provider;

  setUp(() async {
    db = await VoimaDatabase.openInMemory(databaseFactoryFfi);
    provider = ExerciseProvider(
      exerciseRepository: SqliteExerciseRepository(db),
      workoutRepository: SqliteWorkoutRepository(db),
    );
    await provider.loadAll();
  });

  tearDown(() async {
    await db.close();
  });

  group('ExerciseProvider', () {
    test('creates groups, prevents case-insensitive duplicates, and filters',
        () async {
      final legs = await provider.createGroup('Legs');
      final arms = await provider.createGroup('Arms');

      expect(provider.hasGroupWithName('legs'), isTrue);
      expect(provider.hasGroupWithName('Legs', excludeId: legs.id), isFalse);

      await provider.createExercise(
        name: 'Back Squat',
        groupId: legs.id,
        restSeconds: 120,
      );
      await provider.createExercise(
        name: 'Hammer Curl',
        groupId: arms.id,
        restSeconds: 60,
      );
      await provider.createExercise(name: 'Plank');

      expect(provider.filteredExercises.length, 3);

      provider.selectGroup(legs.id);
      expect(provider.filteredExercises.map((e) => e.name), ['Back Squat']);

      provider.selectGroup(ExerciseProvider.ungroupedFilterId);
      expect(provider.filteredExercises.map((e) => e.name), ['Plank']);
    });

    test('resets selectedGroupId when the active filter group is deleted',
        () async {
      final legs = await provider.createGroup('Legs');
      provider.selectGroup(legs.id);
      expect(provider.selectedGroupId, legs.id);

      await provider.deleteGroup(legs.id!);
      expect(provider.selectedGroupId, isNull);
    });
  });
}
