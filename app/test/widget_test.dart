import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/main.dart';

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

  group('AppShell navigation and localization', () {
    testWidgets('renders all 4 tabs and switches screens in English',
        (tester) async {
      await tester.pumpWidget(
        VoimaApp(
          exerciseRepository: exerciseRepo,
          workoutRepository: workoutRepo,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      // Default tab: Workouts
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Build'), findsOneWidget);
      expect(find.text('Exercises'), findsWidgets);
      expect(
        find.text('Start a free workout or create your first training plan.'),
        findsOneWidget,
      );

      // Switch to History tab
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(
        find.text('Completed workouts will appear here with date and time.'),
        findsOneWidget,
      );

      // Switch to Build tab
      await tester.tap(find.text('Build'));
      await tester.pumpAndSettle();
      expect(
        find.text('Combine your exercises into reusable workout templates.'),
        findsOneWidget,
      );

      // Switch to Exercises tab
      await tester.tap(find.text('Exercises').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Create your own groups and add exercises to get started.'),
        findsOneWidget,
      );
    });

    testWidgets('renders localized Finnish labels via .arb', (tester) async {
      await tester.pumpWidget(
        VoimaApp(
          exerciseRepository: exerciseRepo,
          workoutRepository: workoutRepo,
          locale: const Locale('fi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Treenit'), findsOneWidget);
      expect(find.text('Historia'), findsOneWidget);
      expect(find.text('Rakenna'), findsOneWidget);
      expect(find.text('Liikkeet'), findsWidgets);
      expect(find.text('Suunnitellut treenit'), findsWidgets);
    });
  });
}
