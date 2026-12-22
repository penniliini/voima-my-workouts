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
    test('supports multi-group assignment, duplicate checks, and filtering',
        () async {
      final legs = await provider.createGroup('Legs');
      final warmup = await provider.createGroup('Warm-up');

      expect(provider.hasGroupWithName('legs'), isTrue);
      expect(provider.hasGroupWithName('Legs', excludeId: legs.id), isFalse);

      await provider.createExercise(
        name: 'Bodyweight Squat',
        groupIds: [legs.id!, warmup.id!],
        restSeconds: 60,
      );
      await provider.createExercise(
        name: 'Plank',
      );

      expect(provider.filteredExercises.length, 2);

      provider.selectGroup(legs.id);
      expect(
        provider.filteredExercises.map((e) => e.name),
        ['Bodyweight Squat'],
      );

      provider.selectGroup(warmup.id);
      expect(
        provider.filteredExercises.map((e) => e.name),
        ['Bodyweight Squat'],
      );

      provider.selectGroup(ExerciseProvider.ungroupedFilterId);
      expect(provider.filteredExercises.map((e) => e.name), ['Plank']);

      // Combined group + case-insensitive name search
      expect(
        provider
            .filterExercises(groupId: legs.id, query: 'squat')
            .map((e) => e.name),
        ['Bodyweight Squat'],
      );
      expect(
        provider.filterExercises(groupId: legs.id, query: 'plank'),
        isEmpty,
      );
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
