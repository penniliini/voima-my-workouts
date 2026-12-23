// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Voima';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navHistory => 'History';

  @override
  String get navTemplates => 'Templates';

  @override
  String get navExercises => 'Exercises';

  @override
  String get workoutsTitle => 'Workouts';

  @override
  String get workoutsEmptySubtitle =>
      'Start a free workout or schedule a workout from your templates.';

  @override
  String get historyTitle => 'Workout History';

  @override
  String get historyEmptySubtitle =>
      'Completed workouts will appear here with date and time.';

  @override
  String get templatesTitle => 'Workout Templates';

  @override
  String get templatesEmptySubtitle =>
      'Create reusable workout programs and reorder them to match your routine.';

  @override
  String get addProgram => 'Add new program';

  @override
  String get editProgram => 'Edit program';

  @override
  String get deleteProgram => 'Delete program';

  @override
  String deleteProgramConfirm(String name) {
    return 'Delete \"$name\"? Your completed workout history will not be affected.';
  }

  @override
  String get programNameLabel => 'Program name';

  @override
  String get programNameHint => 'e.g. Leg Day A, Upper Body';

  @override
  String get programNameRequired => 'Please enter a program name.';

  @override
  String get programExercisesLabel => 'Exercises';

  @override
  String get programExercisesEmpty =>
      'Add exercises to build this workout program.';

  @override
  String get pickExercises => 'Add exercises';

  @override
  String exercisesCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
      zero: 'No exercises',
    );
    return '$_temp0';
  }

  @override
  String targetSetsShort(int count) {
    return '$count sets';
  }

  @override
  String get dragToReorderHint => 'Drag handle to reorder';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String get exercisesEmptySubtitle =>
      'Add exercises and assign them to your own groups to get started.';

  @override
  String get filterByGroup => 'Filter by group';

  @override
  String get allGroups => 'All groups';

  @override
  String get ungrouped => 'Ungrouped';

  @override
  String get addGroup => 'New group';

  @override
  String get editGroup => 'Rename group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String deleteGroupConfirm(String name) {
    return 'Delete group \"$name\"? Exercises will remain saved.';
  }

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameHint => 'e.g. Legs, Upper Body, Warm-up';

  @override
  String get groupNameRequired => 'Please enter a group name.';

  @override
  String get groupAlreadyExists => 'A group with this name already exists.';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get deleteExercise => 'Delete exercise';

  @override
  String deleteExerciseConfirm(String name) {
    return 'Delete \"$name\"? This also removes its recorded sets from history.';
  }

  @override
  String get exerciseNameLabel => 'Exercise name';

  @override
  String get exerciseNameHint => 'e.g. Back Squat, Bench Press';

  @override
  String get exerciseNameRequired => 'Please enter an exercise name.';

  @override
  String get exerciseGroupsLabel => 'Groups';

  @override
  String get noGroupsCreatedYet =>
      'No groups yet. Create one to organize exercises.';

  @override
  String get restTimeLabel => 'Rest time';

  @override
  String get restMinutesLabel => 'Minutes';

  @override
  String get restSecondsShortLabel => 'Seconds';

  @override
  String get restMinutesInvalid => 'Enter 0 or more.';

  @override
  String get restSecondsRangeInvalid => 'Enter 0–59.';

  @override
  String get restMinUnit => 'min';

  @override
  String get restSecUnit => 's';

  @override
  String restBadge(String duration) {
    return '$duration rest';
  }

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesHint => 'Seat height, grip, technique cues...';

  @override
  String get latestPerformanceLabel => 'Latest';

  @override
  String get noHistoryYet => 'No sets recorded yet';

  @override
  String setsCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get exerciseHistoryTitle => 'Exercise History';

  @override
  String get progressChartComingSoon =>
      'Progress chart (reps & weight) will appear here once workouts are logged.';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get targetRepsLabel => 'Reps';

  @override
  String get targetRepsMinHint => 'Min';

  @override
  String get targetRepsMaxHint => 'Max';

  @override
  String get lastWorkoutLabel => 'Last workout';

  @override
  String get noWorkoutsYet => 'No completed workouts yet';

  @override
  String get activeWorkoutBannerTitle => 'Workout in progress';

  @override
  String get resumeWorkout => 'Resume workout';

  @override
  String get startFreeWorkout => 'Start free workout';

  @override
  String get startFromTemplate => 'Start from template';

  @override
  String get freeWorkoutDefaultName => 'Free Workout';

  @override
  String get scheduleWorkout => 'Schedule workout';

  @override
  String get scheduledWorkoutsTitle => 'Planned workouts';

  @override
  String get noScheduledWorkouts =>
      'No planned workouts yet. Schedule one from your templates.';

  @override
  String get selectProgramLabel => 'Program';

  @override
  String get plannedDateLabel => 'Planned date';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get deleteScheduledWorkout => 'Remove planned workout';

  @override
  String deleteScheduledWorkoutConfirm(String name) {
    return 'Remove \"$name\" from planned workouts?';
  }

  @override
  String get noTemplatesAvailable =>
      'Create a workout template in the Templates tab first.';

  @override
  String get editStartTime => 'Edit start time';

  @override
  String startedAtShort(String time) {
    return 'Started $time';
  }

  @override
  String get startTimeCannotBeFuture => 'Start time cannot be in the future.';

  @override
  String get completedExercisesTitle => 'Completed';

  @override
  String get upcomingExercisesTitle => 'Up next';

  @override
  String get previousSessionsEmpty =>
      'No previous sessions recorded for this exercise.';

  @override
  String targetPlanBadge(int sets, String reps) {
    return 'Plan: $sets × $reps';
  }

  @override
  String get repsColumnLabel => 'Reps';

  @override
  String get weightColumnLabel => 'Weight (kg)';

  @override
  String get addSet => 'Add set';

  @override
  String get markExerciseDone => 'Done with exercise';

  @override
  String get addExerciseToWorkout => 'Add exercise';

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String get finishWorkoutConfirm => 'Finish and save this workout to history?';

  @override
  String get discardWorkout => 'Discard workout';

  @override
  String get discardWorkoutConfirm =>
      'Discard this active workout and all its unsaved sets?';

  @override
  String get workoutSummaryTitle => 'Workout completed';

  @override
  String workoutDurationMinutes(int minutes) {
    return 'Duration: $minutes min';
  }

  @override
  String workoutSetsCompleted(int count) {
    return 'Logged sets: $count';
  }

  @override
  String get activeWorkoutEmpty =>
      'Add your first exercise to start logging sets.';

  @override
  String get viewHistoryTooltip => 'Exercise history';

  @override
  String showMoreHistory(int count) {
    return 'Show all ($count)';
  }

  @override
  String get allSessionsTitle => 'All sessions';

  @override
  String get searchHistoryHint => 'Search by workout, location, or date...';

  @override
  String get searchExercisesHint => 'Search exercises...';

  @override
  String get noMatchingWorkouts => 'No workouts match your search.';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get editPastWorkoutTitle => 'Edit past workout?';

  @override
  String get editPastWorkoutConfirm =>
      'You are about to modify a completed workout from history. Are you sure?';

  @override
  String get editPastWorkoutAction => 'Edit anyway';

  @override
  String get deleteWorkoutTitle => 'Delete workout';

  @override
  String deleteWorkoutConfirm(String name) {
    return 'Delete \"$name\" from history? All recorded sets in this workout will be removed.';
  }

  @override
  String get editSetTitle => 'Edit set';

  @override
  String get invalidReps => 'Enter a valid number of reps (1 or more).';

  @override
  String get invalidWeight => 'Enter a valid weight (0 or more).';

  @override
  String get noSetsInWorkout => 'No sets were recorded in this workout.';

  @override
  String get editingModeActive => 'Editing past workout';

  @override
  String get setCommentTitle => 'Set comment';

  @override
  String get setCommentHint => 'e.g. Easy, max effort, grip slipped...';

  @override
  String get setCommentTooltip => 'Add or edit set comment';

  @override
  String get dataTransferTitle => 'Import & Export';

  @override
  String get dataTransferTooltip => 'Import or export CSV';

  @override
  String get exportCsvTitle => 'Export workouts (CSV)';

  @override
  String get exportCsvSubtitle =>
      'Save or share all completed workouts as an Excel-compatible CSV file.';

  @override
  String get exportCsvEmpty => 'No completed workouts to export yet.';

  @override
  String get importCsvTitle => 'Import CSV (workouts or programs)';

  @override
  String get importCsvSubtitle =>
      'Auto-detects workout history or workout programs. Missing exercises and groups are created automatically.';

  @override
  String importSuccessSummary(int sessions, int sets, int skipped) {
    return 'Imported $sessions workouts and $sets sets ($skipped skipped).';
  }

  @override
  String get importFailedMessage =>
      'Could not import file. Make sure it uses the Voima CSV format.';

  @override
  String get chartTitle => 'Progress';

  @override
  String get chartLegendReps => 'Reps';

  @override
  String get chartLegendWeight => 'Max kg';

  @override
  String get chartExpandTooltip => 'Expand full chart';

  @override
  String chartLastSessions(int count) {
    return 'Last $count sessions';
  }

  @override
  String get locationLabel => 'Location (optional)';

  @override
  String get locationHint => 'e.g. Home gym, Visiting gym...';

  @override
  String get editLocation => 'Workout location';

  @override
  String get noLocationSet => 'Add location';

  @override
  String get metricTypeLabel => 'Tracking type';

  @override
  String get metricStrength => 'Strength';

  @override
  String get metricCardio => 'Cardio / Time';

  @override
  String get durationMinColumnLabel => 'Min';

  @override
  String get durationSecColumnLabel => 'Sec';

  @override
  String get distanceKmColumnLabel => 'km';

  @override
  String get invalidDuration => 'Enter a valid duration (at least 1 second).';

  @override
  String get invalidDistance => 'Enter a valid distance (0 or more km).';

  @override
  String get chartLegendDuration => 'Min';

  @override
  String get chartLegendDistance => 'km';

  @override
  String get timerTitle => 'Countdown timer';

  @override
  String get timerQuickPresets => 'Quick presets';

  @override
  String get timerCustomLabel => 'Custom duration';

  @override
  String get timerStart => 'Start';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerStop => 'Stop';

  @override
  String get timerRestart => 'Restart';

  @override
  String get timerDoneMessage => 'Time\'s up!';

  @override
  String get statMaxSet => 'Best set';

  @override
  String get statTotalSets => 'Total sets';

  @override
  String get statTotalDistance => 'Total distance';

  @override
  String get statTotalEntries => 'Total logs';

  @override
  String get renameWorkoutTitle => 'Rename workout';

  @override
  String get workoutNameLabel => 'Workout name';

  @override
  String get workoutNameRequired => 'Workout name cannot be empty.';

  @override
  String get exportProgramsCsvTitle => 'Export programs (CSV)';

  @override
  String get exportProgramsCsvSubtitle =>
      'Share or back up all saved workout templates with exercises and groups.';

  @override
  String get exportProgramsEmpty => 'No saved workout programs to export yet.';

  @override
  String importProgramsSuccessSummary(
    int programs,
    int exercises,
    int skipped,
  ) {
    return 'Imported $programs programs and $exercises exercises ($skipped skipped).';
  }

  @override
  String get saveAsProgramTooltip => 'Save as workout program';

  @override
  String get saveAsProgramTitle => 'Save as program';

  @override
  String savedAsProgramMessage(String name) {
    return 'Saved \"$name\" to Templates.';
  }
}
