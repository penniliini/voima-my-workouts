import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Voima'**
  String get appTitle;

  /// No description provided for @navWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get navWorkouts;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get navTemplates;

  /// No description provided for @navExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get navExercises;

  /// No description provided for @workoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workoutsTitle;

  /// No description provided for @workoutsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start a free workout or schedule a workout from your templates.'**
  String get workoutsEmptySubtitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout History'**
  String get historyTitle;

  /// No description provided for @historyEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed workouts will appear here with date and time.'**
  String get historyEmptySubtitle;

  /// No description provided for @templatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout Templates'**
  String get templatesTitle;

  /// No description provided for @templatesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create reusable workout programs and reorder them to match your routine.'**
  String get templatesEmptySubtitle;

  /// No description provided for @addProgram.
  ///
  /// In en, this message translates to:
  /// **'Add new program'**
  String get addProgram;

  /// No description provided for @editProgram.
  ///
  /// In en, this message translates to:
  /// **'Edit program'**
  String get editProgram;

  /// No description provided for @deleteProgram.
  ///
  /// In en, this message translates to:
  /// **'Delete program'**
  String get deleteProgram;

  /// No description provided for @deleteProgramConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Your completed workout history will not be affected.'**
  String deleteProgramConfirm(String name);

  /// No description provided for @programNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Program name'**
  String get programNameLabel;

  /// No description provided for @programNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Leg Day A, Upper Body'**
  String get programNameHint;

  /// No description provided for @programNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a program name.'**
  String get programNameRequired;

  /// No description provided for @programExercisesLabel.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get programExercisesLabel;

  /// No description provided for @programExercisesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add exercises to build this workout program.'**
  String get programExercisesEmpty;

  /// No description provided for @pickExercises.
  ///
  /// In en, this message translates to:
  /// **'Add exercises'**
  String get pickExercises;

  /// No description provided for @exercisesCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No exercises} =1{1 exercise} other{{count} exercises}}'**
  String exercisesCountSummary(int count);

  /// No description provided for @targetSetsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} sets'**
  String targetSetsShort(int count);

  /// No description provided for @dragToReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag handle to reorder'**
  String get dragToReorderHint;

  /// No description provided for @exercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercisesTitle;

  /// No description provided for @exercisesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add exercises and assign them to your own groups to get started.'**
  String get exercisesEmptySubtitle;

  /// No description provided for @filterByGroup.
  ///
  /// In en, this message translates to:
  /// **'Filter by group'**
  String get filterByGroup;

  /// No description provided for @allGroups.
  ///
  /// In en, this message translates to:
  /// **'All groups'**
  String get allGroups;

  /// No description provided for @ungrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get ungrouped;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get addGroup;

  /// No description provided for @editGroup.
  ///
  /// In en, this message translates to:
  /// **'Rename group'**
  String get editGroup;

  /// No description provided for @deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get deleteGroup;

  /// No description provided for @deleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete group \"{name}\"? Exercises will remain saved.'**
  String deleteGroupConfirm(String name);

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Legs, Upper Body, Warm-up'**
  String get groupNameHint;

  /// No description provided for @groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a group name.'**
  String get groupNameRequired;

  /// No description provided for @groupAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A group with this name already exists.'**
  String get groupAlreadyExists;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get editExercise;

  /// No description provided for @deleteExercise.
  ///
  /// In en, this message translates to:
  /// **'Delete exercise'**
  String get deleteExercise;

  /// No description provided for @deleteExerciseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This also removes its recorded sets from history.'**
  String deleteExerciseConfirm(String name);

  /// No description provided for @exerciseNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Exercise name'**
  String get exerciseNameLabel;

  /// No description provided for @exerciseNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Back Squat, Bench Press'**
  String get exerciseNameHint;

  /// No description provided for @exerciseNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an exercise name.'**
  String get exerciseNameRequired;

  /// No description provided for @exerciseGroupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get exerciseGroupsLabel;

  /// No description provided for @noGroupsCreatedYet.
  ///
  /// In en, this message translates to:
  /// **'No groups yet. Create one to organize exercises.'**
  String get noGroupsCreatedYet;

  /// No description provided for @restTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Rest time'**
  String get restTimeLabel;

  /// No description provided for @restMinutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get restMinutesLabel;

  /// No description provided for @restSecondsShortLabel.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get restSecondsShortLabel;

  /// No description provided for @restMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 or more.'**
  String get restMinutesInvalid;

  /// No description provided for @restSecondsRangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 0–59.'**
  String get restSecondsRangeInvalid;

  /// No description provided for @restMinUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get restMinUnit;

  /// No description provided for @restSecUnit.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get restSecUnit;

  /// No description provided for @restBadge.
  ///
  /// In en, this message translates to:
  /// **'{duration} rest'**
  String restBadge(String duration);

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Seat height, grip, technique cues...'**
  String get notesHint;

  /// No description provided for @latestPerformanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latestPerformanceLabel;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No sets recorded yet'**
  String get noHistoryYet;

  /// No description provided for @setsCountSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set} other{{count} sets}}'**
  String setsCountSummary(int count);

  /// No description provided for @exerciseHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise History'**
  String get exerciseHistoryTitle;

  /// No description provided for @progressChartComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Progress chart (reps & weight) will appear here once workouts are logged.'**
  String get progressChartComingSoon;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @targetRepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get targetRepsLabel;

  /// No description provided for @targetRepsMinHint.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get targetRepsMinHint;

  /// No description provided for @targetRepsMaxHint.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get targetRepsMaxHint;

  /// No description provided for @lastWorkoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Last workout'**
  String get lastWorkoutLabel;

  /// No description provided for @noWorkoutsYet.
  ///
  /// In en, this message translates to:
  /// **'No completed workouts yet'**
  String get noWorkoutsYet;

  /// No description provided for @activeWorkoutBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout in progress'**
  String get activeWorkoutBannerTitle;

  /// No description provided for @resumeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Resume workout'**
  String get resumeWorkout;

  /// No description provided for @startFreeWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start free workout'**
  String get startFreeWorkout;

  /// No description provided for @startFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Start from template'**
  String get startFromTemplate;

  /// No description provided for @freeWorkoutDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Free Workout'**
  String get freeWorkoutDefaultName;

  /// No description provided for @scheduleWorkout.
  ///
  /// In en, this message translates to:
  /// **'Schedule workout'**
  String get scheduleWorkout;

  /// No description provided for @scheduledWorkoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned workouts'**
  String get scheduledWorkoutsTitle;

  /// No description provided for @noScheduledWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No planned workouts yet. Schedule one from your templates.'**
  String get noScheduledWorkouts;

  /// No description provided for @selectProgramLabel.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get selectProgramLabel;

  /// No description provided for @plannedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned date'**
  String get plannedDateLabel;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @deleteScheduledWorkout.
  ///
  /// In en, this message translates to:
  /// **'Remove planned workout'**
  String get deleteScheduledWorkout;

  /// No description provided for @deleteScheduledWorkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from planned workouts?'**
  String deleteScheduledWorkoutConfirm(String name);

  /// No description provided for @noTemplatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Create a workout template in the Templates tab first.'**
  String get noTemplatesAvailable;

  /// No description provided for @editStartTime.
  ///
  /// In en, this message translates to:
  /// **'Edit start time'**
  String get editStartTime;

  /// No description provided for @startedAtShort.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String startedAtShort(String time);

  /// No description provided for @startTimeCannotBeFuture.
  ///
  /// In en, this message translates to:
  /// **'Start time cannot be in the future.'**
  String get startTimeCannotBeFuture;

  /// No description provided for @completedExercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedExercisesTitle;

  /// No description provided for @upcomingExercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upcomingExercisesTitle;

  /// No description provided for @previousSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No previous sessions recorded for this exercise.'**
  String get previousSessionsEmpty;

  /// No description provided for @targetPlanBadge.
  ///
  /// In en, this message translates to:
  /// **'Plan: {sets} × {reps}'**
  String targetPlanBadge(int sets, String reps);

  /// No description provided for @repsColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get repsColumnLabel;

  /// No description provided for @weightColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightColumnLabel;

  /// No description provided for @addSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get addSet;

  /// No description provided for @markExerciseDone.
  ///
  /// In en, this message translates to:
  /// **'Done with exercise'**
  String get markExerciseDone;

  /// No description provided for @addExerciseToWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExerciseToWorkout;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get finishWorkout;

  /// No description provided for @finishWorkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Finish and save this workout to history?'**
  String get finishWorkoutConfirm;

  /// No description provided for @discardWorkout.
  ///
  /// In en, this message translates to:
  /// **'Discard workout'**
  String get discardWorkout;

  /// No description provided for @discardWorkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard this active workout and all its unsaved sets?'**
  String get discardWorkoutConfirm;

  /// No description provided for @workoutSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Workout completed'**
  String get workoutSummaryTitle;

  /// No description provided for @workoutDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration: {minutes} min'**
  String workoutDurationMinutes(int minutes);

  /// No description provided for @workoutSetsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Logged sets: {count}'**
  String workoutSetsCompleted(int count);

  /// No description provided for @activeWorkoutEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your first exercise to start logging sets.'**
  String get activeWorkoutEmpty;

  /// No description provided for @viewHistoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exercise history'**
  String get viewHistoryTooltip;

  /// No description provided for @showMoreHistory.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String showMoreHistory(int count);

  /// No description provided for @allSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'All sessions'**
  String get allSessionsTitle;

  /// No description provided for @searchHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search by workout, location, or date...'**
  String get searchHistoryHint;

  /// No description provided for @searchExercisesHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises...'**
  String get searchExercisesHint;

  /// No description provided for @noMatchingWorkouts.
  ///
  /// In en, this message translates to:
  /// **'No workouts match your search.'**
  String get noMatchingWorkouts;

  /// No description provided for @durationShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationShort(int minutes);

  /// No description provided for @editPastWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit past workout?'**
  String get editPastWorkoutTitle;

  /// No description provided for @editPastWorkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'You are about to modify a completed workout from history. Are you sure?'**
  String get editPastWorkoutConfirm;

  /// No description provided for @editPastWorkoutAction.
  ///
  /// In en, this message translates to:
  /// **'Edit anyway'**
  String get editPastWorkoutAction;

  /// No description provided for @deleteWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete workout'**
  String get deleteWorkoutTitle;

  /// No description provided for @deleteWorkoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" from history? All recorded sets in this workout will be removed.'**
  String deleteWorkoutConfirm(String name);

  /// No description provided for @editSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit set'**
  String get editSetTitle;

  /// No description provided for @invalidReps.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number of reps (1 or more).'**
  String get invalidReps;

  /// No description provided for @invalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight (0 or more).'**
  String get invalidWeight;

  /// No description provided for @noSetsInWorkout.
  ///
  /// In en, this message translates to:
  /// **'No sets were recorded in this workout.'**
  String get noSetsInWorkout;

  /// No description provided for @editingModeActive.
  ///
  /// In en, this message translates to:
  /// **'Editing past workout'**
  String get editingModeActive;

  /// No description provided for @setCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Set comment'**
  String get setCommentTitle;

  /// No description provided for @setCommentHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Easy, max effort, grip slipped...'**
  String get setCommentHint;

  /// No description provided for @setCommentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add or edit set comment'**
  String get setCommentTooltip;

  /// No description provided for @dataTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Import & Export'**
  String get dataTransferTitle;

  /// No description provided for @dataTransferTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import or export CSV'**
  String get dataTransferTooltip;

  /// No description provided for @exportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export workouts (CSV)'**
  String get exportCsvTitle;

  /// No description provided for @exportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or share all completed workouts as an Excel-compatible CSV file.'**
  String get exportCsvSubtitle;

  /// No description provided for @exportCsvEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed workouts to export yet.'**
  String get exportCsvEmpty;

  /// No description provided for @importCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Import CSV (workouts or programs)'**
  String get importCsvTitle;

  /// No description provided for @importCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-detects workout history or workout programs. Missing exercises and groups are created automatically.'**
  String get importCsvSubtitle;

  /// No description provided for @importSuccessSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {sessions} workouts and {sets} sets ({skipped} skipped).'**
  String importSuccessSummary(int sessions, int sets, int skipped);

  /// No description provided for @importFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not import file. Make sure it uses the Voima CSV format.'**
  String get importFailedMessage;

  /// No description provided for @chartTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get chartTitle;

  /// No description provided for @chartLegendReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get chartLegendReps;

  /// No description provided for @chartLegendWeight.
  ///
  /// In en, this message translates to:
  /// **'Max kg'**
  String get chartLegendWeight;

  /// No description provided for @chartExpandTooltip.
  ///
  /// In en, this message translates to:
  /// **'Expand full chart'**
  String get chartExpandTooltip;

  /// No description provided for @chartLastSessions.
  ///
  /// In en, this message translates to:
  /// **'Last {count} sessions'**
  String chartLastSessions(int count);

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get locationLabel;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Home gym, Visiting gym...'**
  String get locationHint;

  /// No description provided for @editLocation.
  ///
  /// In en, this message translates to:
  /// **'Workout location'**
  String get editLocation;

  /// No description provided for @noLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get noLocationSet;

  /// No description provided for @metricTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Tracking type'**
  String get metricTypeLabel;

  /// No description provided for @metricStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get metricStrength;

  /// No description provided for @metricCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio / Time'**
  String get metricCardio;

  /// No description provided for @durationMinColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get durationMinColumnLabel;

  /// No description provided for @durationSecColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Sec'**
  String get durationSecColumnLabel;

  /// No description provided for @distanceKmColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get distanceKmColumnLabel;

  /// No description provided for @invalidDuration.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid duration (at least 1 second).'**
  String get invalidDuration;

  /// No description provided for @invalidDistance.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid distance (0 or more km).'**
  String get invalidDistance;

  /// No description provided for @chartLegendDuration.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get chartLegendDuration;

  /// No description provided for @chartLegendDistance.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get chartLegendDistance;

  /// No description provided for @timerTitle.
  ///
  /// In en, this message translates to:
  /// **'Countdown timer'**
  String get timerTitle;

  /// No description provided for @timerQuickPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get timerQuickPresets;

  /// No description provided for @timerCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom duration'**
  String get timerCustomLabel;

  /// No description provided for @timerStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get timerStart;

  /// No description provided for @timerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get timerResume;

  /// No description provided for @timerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get timerStop;

  /// No description provided for @timerRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get timerRestart;

  /// No description provided for @timerDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get timerDoneMessage;

  /// No description provided for @statMaxSet.
  ///
  /// In en, this message translates to:
  /// **'Best set'**
  String get statMaxSet;

  /// No description provided for @statTotalSets.
  ///
  /// In en, this message translates to:
  /// **'Total sets'**
  String get statTotalSets;

  /// No description provided for @statTotalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get statTotalDistance;

  /// No description provided for @statTotalEntries.
  ///
  /// In en, this message translates to:
  /// **'Total logs'**
  String get statTotalEntries;

  /// No description provided for @renameWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename workout'**
  String get renameWorkoutTitle;

  /// No description provided for @workoutNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get workoutNameLabel;

  /// No description provided for @workoutNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Workout name cannot be empty.'**
  String get workoutNameRequired;

  /// No description provided for @exportProgramsCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export programs (CSV)'**
  String get exportProgramsCsvTitle;

  /// No description provided for @exportProgramsCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share or back up all saved workout templates with exercises and groups.'**
  String get exportProgramsCsvSubtitle;

  /// No description provided for @exportProgramsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved workout programs to export yet.'**
  String get exportProgramsEmpty;

  /// No description provided for @importProgramsSuccessSummary.
  ///
  /// In en, this message translates to:
  /// **'Imported {programs} programs and {exercises} exercises ({skipped} skipped).'**
  String importProgramsSuccessSummary(int programs, int exercises, int skipped);

  /// No description provided for @saveAsProgramTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save as workout program'**
  String get saveAsProgramTooltip;

  /// No description provided for @saveAsProgramTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as program'**
  String get saveAsProgramTitle;

  /// No description provided for @savedAsProgramMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{name}\" to Templates.'**
  String savedAsProgramMessage(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fi':
      return AppLocalizationsFi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
