// Application entry point: opens local SQLite storage and wires Provider state.
// Configures Material 3 Light/Dark themes and .arb localization (EN/FI).

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/data/database/voima_database.dart';
import 'package:voima/data/repositories/sqlite_exercise_repository.dart';
import 'package:voima/data/repositories/sqlite_workout_repository.dart';
import 'package:voima/data/transfer/workout_transfer_service.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';
import 'package:voima/domain/repositories/workout_repository.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/app_shell.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/state/workout_timer_provider.dart';
import 'package:voima/presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await VoimaDatabase.open();
  final exerciseRepository = SqliteExerciseRepository(db);
  final workoutRepository = SqliteWorkoutRepository(db);

  runApp(
    VoimaApp(
      exerciseRepository: exerciseRepository,
      workoutRepository: workoutRepository,
    ),
  );
}

class VoimaApp extends StatelessWidget {
  const VoimaApp({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
    this.locale,
  });

  final ExerciseRepository exerciseRepository;
  final WorkoutRepository workoutRepository;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WorkoutTransferService>.value(
          value: WorkoutTransferService(
            exerciseRepository: exerciseRepository,
            workoutRepository: workoutRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ExerciseProvider(
            exerciseRepository: exerciseRepository,
            workoutRepository: workoutRepository,
          )..loadAll(),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutProvider(
            workoutRepository: workoutRepository,
          )..loadAll(),
        ),
        ChangeNotifierProvider(
          create: (_) => ActiveWorkoutProvider(
            workoutRepository: workoutRepository,
          )..restoreIfAny(),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutTimerProvider(),
        ),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AppShell(),
      ),
    );
  }
}
