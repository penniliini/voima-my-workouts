// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get appTitle => 'Voima';

  @override
  String get navWorkouts => 'Treenit';

  @override
  String get navHistory => 'Historia';

  @override
  String get navTemplates => 'Treenipohjat';

  @override
  String get navExercises => 'Liikkeet';

  @override
  String get workoutsTitle => 'Treenit';

  @override
  String get workoutsEmptySubtitle =>
      'Aloita vapaa treeni tai aikatauluta treeni pohjistasi.';

  @override
  String get historyTitle => 'Treenihistoria';

  @override
  String get historyEmptySubtitle =>
      'Tehdyt treenit näkyvät täällä päivämäärän ja kellonajan kanssa.';

  @override
  String get templatesTitle => 'Treenipohjat';

  @override
  String get templatesEmptySubtitle =>
      'Luo uudelleenkäytettäviä treeniohjelmia ja järjestele ne haluamaasi järjestykseen.';

  @override
  String get addProgram => 'Lisää uusi ohjelma';

  @override
  String get editProgram => 'Muokkaa ohjelmaa';

  @override
  String get deleteProgram => 'Poista ohjelma';

  @override
  String deleteProgramConfirm(String name) {
    return 'Poistetaanko \"$name\"? Valmiiden treenien historia säilyy.';
  }

  @override
  String get programNameLabel => 'Ohjelman nimi';

  @override
  String get programNameHint => 'esim. Jalkapäivä A, Yläkroppa';

  @override
  String get programNameRequired => 'Anna ohjelmalle nimi.';

  @override
  String get programExercisesLabel => 'Liikkeet';

  @override
  String get programExercisesEmpty =>
      'Lisää liikkeitä rakentaaksesi treeniohjelman.';

  @override
  String get pickExercises => 'Lisää liikkeitä';

  @override
  String exercisesCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liikettä',
      one: '1 liike',
      zero: 'Ei liikkeitä',
    );
    return '$_temp0';
  }

  @override
  String targetSetsShort(int count) {
    return '$count sarjaa';
  }

  @override
  String get dragToReorderHint => 'Vaihda järjestystä raahaamalla';

  @override
  String get exercisesTitle => 'Liikkeet';

  @override
  String get exercisesEmptySubtitle =>
      'Lisää liikkeitä ja luo niille omat ryhmät aloittaaksesi.';

  @override
  String get filterByGroup => 'Suodata ryhmän mukaan';

  @override
  String get allGroups => 'Kaikki ryhmät';

  @override
  String get ungrouped => 'Ei ryhmää';

  @override
  String get addGroup => 'Uusi ryhmä';

  @override
  String get editGroup => 'Nimeä ryhmä';

  @override
  String get deleteGroup => 'Poista ryhmä';

  @override
  String deleteGroupConfirm(String name) {
    return 'Poistetaanko ryhmä \"$name\"? Liikkeet säilyvät.';
  }

  @override
  String get groupNameLabel => 'Ryhmän nimi';

  @override
  String get groupNameHint => 'esim. Jalat, Yläkroppa, Alkulämppä';

  @override
  String get groupNameRequired => 'Anna ryhmälle nimi.';

  @override
  String get groupAlreadyExists => 'Tämän niminen ryhmä on jo olemassa.';

  @override
  String get addExercise => 'Lisää liike';

  @override
  String get editExercise => 'Muokkaa liikettä';

  @override
  String get deleteExercise => 'Poista liike';

  @override
  String deleteExerciseConfirm(String name) {
    return 'Poistetaanko \"$name\"? Myös liikkeen kirjatut sarjat poistuvat historiasta.';
  }

  @override
  String get exerciseNameLabel => 'Liikkeen nimi';

  @override
  String get exerciseNameHint => 'esim. Takakyykky, Penkkipunnerrus';

  @override
  String get exerciseNameRequired => 'Anna liikkeelle nimi.';

  @override
  String get exerciseGroupsLabel => 'Ryhmät';

  @override
  String get noGroupsCreatedYet =>
      'Ei vielä ryhmiä. Luo ryhmä järjestääksesi liikkeitä.';

  @override
  String get restTimeLabel => 'Sarjatauko';

  @override
  String get restMinutesLabel => 'Minuutit';

  @override
  String get restSecondsShortLabel => 'Sekunnit';

  @override
  String get restMinutesInvalid => 'Anna 0 tai suurempi.';

  @override
  String get restSecondsRangeInvalid => 'Anna 0–59.';

  @override
  String get restMinUnit => 'min';

  @override
  String get restSecUnit => 's';

  @override
  String restBadge(String duration) {
    return '$duration tauko';
  }

  @override
  String get notesLabel => 'Muistiinpanot';

  @override
  String get notesHint => 'Penkin säätö, ote, vinkit...';

  @override
  String get latestPerformanceLabel => 'Viimeksi';

  @override
  String get noHistoryYet => 'Ei vielä kirjattuja sarjoja';

  @override
  String setsCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sarjaa',
      one: '1 sarja',
    );
    return '$_temp0';
  }

  @override
  String get exerciseHistoryTitle => 'Liikkeen historia';

  @override
  String get progressChartComingSoon =>
      'Kehitysdiagrammi (toistot & paino) näkyy täällä kun treenejä kertyy.';

  @override
  String get save => 'Tallenna';

  @override
  String get cancel => 'Peruuta';

  @override
  String get delete => 'Poista';

  @override
  String get edit => 'Muokkaa';

  @override
  String get done => 'Valmis';

  @override
  String get targetRepsLabel => 'Toistot';

  @override
  String get targetRepsMinHint => 'Min';

  @override
  String get targetRepsMaxHint => 'Max';

  @override
  String get lastWorkoutLabel => 'Viimeisin treeni';

  @override
  String get noWorkoutsYet => 'Ei vielä valmiita treenejä';

  @override
  String get activeWorkoutBannerTitle => 'Treeni käynnissä';

  @override
  String get resumeWorkout => 'Jatka treeniä';

  @override
  String get startFreeWorkout => 'Aloita vapaa treeni';

  @override
  String get startFromTemplate => 'Aloita treenipohjasta';

  @override
  String get freeWorkoutDefaultName => 'Vapaa treeni';

  @override
  String get scheduleWorkout => 'Aikatauluta treeni';

  @override
  String get scheduledWorkoutsTitle => 'Suunnitellut treenit';

  @override
  String get noScheduledWorkouts =>
      'Ei vielä aikataulutettuja treenejä. Valitse ohjelma ja päivä.';

  @override
  String get selectProgramLabel => 'Ohjelma';

  @override
  String get plannedDateLabel => 'Suunniteltu päivä';

  @override
  String get startWorkout => 'Aloita treeni';

  @override
  String get deleteScheduledWorkout => 'Poista suunniteltu treeni';

  @override
  String deleteScheduledWorkoutConfirm(String name) {
    return 'Poistetaanko \"$name\" suunnitelluista treeneistä?';
  }

  @override
  String get noTemplatesAvailable =>
      'Luo ensin treenipohja Treenipohjat-välilehdellä.';

  @override
  String get editStartTime => 'Muuta aloitusaikaa';

  @override
  String startedAtShort(String time) {
    return 'Aloitettu $time';
  }

  @override
  String get startTimeCannotBeFuture =>
      'Aloitusaika ei voi olla tulevaisuudessa.';

  @override
  String get completedExercisesTitle => 'Tehdyt liikkeet';

  @override
  String get upcomingExercisesTitle => 'Seuraavat liikkeet';

  @override
  String get previousSessionsEmpty =>
      'Ei aiempia treenikertoja tälle liikkeelle.';

  @override
  String targetPlanBadge(int sets, String reps) {
    return 'Suunnitelma: $sets × $reps';
  }

  @override
  String get repsColumnLabel => 'Toistot';

  @override
  String get weightColumnLabel => 'Paino (kg)';

  @override
  String get addSet => 'Lisää sarja';

  @override
  String get markExerciseDone => 'Liike tehty';

  @override
  String get addExerciseToWorkout => 'Lisää liike';

  @override
  String get finishWorkout => 'Lopeta treeni';

  @override
  String get finishWorkoutConfirm =>
      'Lopetetaanko treeni ja tallennetaan historiaan?';

  @override
  String get discardWorkout => 'Hylkää treeni';

  @override
  String get discardWorkoutConfirm =>
      'Hylätäänkö käynnissä oleva treeni ja sen kirjatut sarjat?';

  @override
  String get workoutSummaryTitle => 'Treeni valmis';

  @override
  String workoutDurationMinutes(int minutes) {
    return 'Kesto: $minutes min';
  }

  @override
  String workoutSetsCompleted(int count) {
    return 'Kirjatut sarjat: $count';
  }

  @override
  String get activeWorkoutEmpty =>
      'Lisää ensimmäinen liike aloittaaksesi kirjaamisen.';

  @override
  String get viewHistoryTooltip => 'Liikkeen historia';

  @override
  String showMoreHistory(int count) {
    return 'Näytä kaikki ($count)';
  }

  @override
  String get allSessionsTitle => 'Kaikki treenikerrat';
}
