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

  @override
  String get searchHistoryHint => 'Hae treenin, paikan tai päivän mukaan...';

  @override
  String get searchExercisesHint => 'Hae liikettä...';

  @override
  String get noMatchingWorkouts => 'Hakua vastaavia treenejä ei löytynyt.';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get editPastWorkoutTitle => 'Muokkaatko mennyttä treeniä?';

  @override
  String get editPastWorkoutConfirm =>
      'Olet muuttamassa historiaan tallennettua treeniä. Oletko varma?';

  @override
  String get editPastWorkoutAction => 'Muokkaa';

  @override
  String get deleteWorkoutTitle => 'Poista treeni';

  @override
  String deleteWorkoutConfirm(String name) {
    return 'Poistetaanko \"$name\" historiasta? Myös kaikki treenin sarjat poistuvat.';
  }

  @override
  String get editSetTitle => 'Muokkaa sarjaa';

  @override
  String get invalidReps => 'Anna kelvollinen toistomäärä (vähintään 1).';

  @override
  String get invalidWeight => 'Anna kelvollinen paino (vähintään 0).';

  @override
  String get noSetsInWorkout => 'Tähän treeniin ei kirjattu sarjoja.';

  @override
  String get editingModeActive => 'Muokataan mennyttä treeniä';

  @override
  String get setCommentTitle => 'Sarjan kommentti';

  @override
  String get setCommentHint => 'esim. Kevyt, ihan maksimi, ote lipesi...';

  @override
  String get setCommentTooltip => 'Lisää tai muokkaa sarjan kommenttia';

  @override
  String get dataTransferTitle => 'Tuonti & Vienti';

  @override
  String get dataTransferTooltip => 'Tuo tai vie CSV-tiedosto';

  @override
  String get exportCsvTitle => 'Vie treenit (CSV)';

  @override
  String get exportCsvSubtitle =>
      'Tallenna tai jaa kaikki valmiit treenit Excel-yhteensopivana CSV-tiedostona.';

  @override
  String get exportCsvEmpty => 'Ei vielä valmiita treenejä vietäväksi.';

  @override
  String get importCsvTitle => 'Tuo CSV (treenit tai ohjelmat)';

  @override
  String get importCsvSubtitle =>
      'Tunnistaa automaattisesti treenihistorian tai treeniohjelmat. Puuttuvat liikkeet ja ryhmät luodaan automaattisesti.';

  @override
  String importSuccessSummary(int sessions, int sets, int skipped) {
    return 'Tuotiin $sessions treeniä ja $sets sarjaa ($skipped ohitettu).';
  }

  @override
  String get importFailedMessage =>
      'Tiedoston tuonti epäonnistui. Varmista että tiedosto on Voima CSV -muodossa.';

  @override
  String get chartTitle => 'Kehitys';

  @override
  String get chartLegendReps => 'Toistot';

  @override
  String get chartLegendWeight => 'Max kg';

  @override
  String get chartExpandTooltip => 'Laajenna koko kaavio';

  @override
  String chartLastSessions(int count) {
    return 'Viimeiset $count treeniä';
  }

  @override
  String get locationLabel => 'Paikka (valinnainen)';

  @override
  String get locationHint => 'esim. Kotisali, Vieras sali...';

  @override
  String get editLocation => 'Treenin paikka';

  @override
  String get noLocationSet => 'Paikka';

  @override
  String get metricTypeLabel => 'Seurantatapa';

  @override
  String get metricStrength => 'Voima';

  @override
  String get metricCardio => 'Kardio / Aika';

  @override
  String get durationMinColumnLabel => 'Min';

  @override
  String get durationSecColumnLabel => 'Sek';

  @override
  String get distanceKmColumnLabel => 'km';

  @override
  String get invalidDuration => 'Anna kelvollinen kesto (vähintään 1 sekunti).';

  @override
  String get invalidDistance => 'Anna kelvollinen matka (vähintään 0 km).';

  @override
  String get chartLegendDuration => 'Min';

  @override
  String get chartLegendDistance => 'km';

  @override
  String get timerTitle => 'Ajastin';

  @override
  String get timerQuickPresets => 'Pikavalinnat';

  @override
  String get timerCustomLabel => 'Oma aika';

  @override
  String get timerStart => 'Käynnistä';

  @override
  String get timerPause => 'Tauko';

  @override
  String get timerResume => 'Jatka';

  @override
  String get timerStop => 'Lopeta';

  @override
  String get timerRestart => 'Uudelleen';

  @override
  String get timerDoneMessage => 'Aika täynnä!';

  @override
  String get statMaxSet => 'Suurin sarja';

  @override
  String get statTotalSets => 'Sarjoja yhteensä';

  @override
  String get statTotalDistance => 'Kilometrit yhteensä';

  @override
  String get statTotalEntries => 'Suoritteita yhteensä';

  @override
  String get renameWorkoutTitle => 'Nimeä treeni uudelleen';

  @override
  String get workoutNameLabel => 'Treenin nimi';

  @override
  String get workoutNameRequired => 'Treenin nimi ei voi olla tyhjä.';

  @override
  String get exportProgramsCsvTitle => 'Vie treeniohjelmat (CSV)';

  @override
  String get exportProgramsCsvSubtitle =>
      'Jaa tai varmuuskopioi tallennetut treenipohjat liikkeineen ja ryhmineen.';

  @override
  String get exportProgramsEmpty =>
      'Ei vielä tallennettuja treeniohjelmia vietäväksi.';

  @override
  String importProgramsSuccessSummary(
    int programs,
    int exercises,
    int skipped,
  ) {
    return 'Tuotiin $programs ohjelmaa ja $exercises liikettä ($skipped ohitettu).';
  }

  @override
  String get saveAsProgramTooltip => 'Tallenna treenipohjaksi';

  @override
  String get saveAsProgramTitle => 'Tallenna treenipohjaksi';

  @override
  String savedAsProgramMessage(String name) {
    return 'Tallennettu treenipohjaksi \"$name\".';
  }
}
