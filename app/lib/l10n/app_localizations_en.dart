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
  String get navBuild => 'Build';

  @override
  String get navExercises => 'Exercises';

  @override
  String get workoutsTitle => 'Planned Workouts';

  @override
  String get workoutsEmptySubtitle =>
      'Start a free workout or create your first training plan.';

  @override
  String get historyTitle => 'Workout History';

  @override
  String get historyEmptySubtitle =>
      'Completed workouts will appear here with date and time.';

  @override
  String get builderTitle => 'Build Workout';

  @override
  String get builderEmptySubtitle =>
      'Combine your exercises into reusable workout templates.';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String get exercisesEmptySubtitle =>
      'Create your own groups and add exercises to get started.';

  @override
  String get allGroups => 'All';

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
    return 'Delete group \"$name\"? Exercises in this group will remain saved as ungrouped.';
  }

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameHint => 'e.g. Legs, Upper Body, Core';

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
  String get exerciseGroupLabel => 'Group';

  @override
  String get noGroupOption => 'No group';

  @override
  String get restSecondsLabel => 'Rest time (seconds)';

  @override
  String get restSecondsHint => 'e.g. 90';

  @override
  String get restSecondsInvalid => 'Enter a valid number of seconds.';

  @override
  String get notesLabel => 'Notes';

  @override
  String get notesHint => 'Seat height, grip, technique cues...';

  @override
  String restDurationShort(int seconds) {
    return '${seconds}s rest';
  }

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
}
