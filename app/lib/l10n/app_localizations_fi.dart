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
  String get navBuild => 'Rakenna';

  @override
  String get navExercises => 'Liikkeet';

  @override
  String get workoutsTitle => 'Suunnitellut treenit';

  @override
  String get workoutsEmptySubtitle =>
      'Aloita vapaa treeni tai rakenna ensimmäinen treenipohja.';

  @override
  String get historyTitle => 'Treenihistoria';

  @override
  String get historyEmptySubtitle =>
      'Tehdyt treenit näkyvät täällä päivämäärän ja kellonajan kanssa.';

  @override
  String get builderTitle => 'Rakenna treeni';

  @override
  String get builderEmptySubtitle => 'Yhdistä liikkeistä omia treenipohjia.';

  @override
  String get exercisesTitle => 'Liikkeet';

  @override
  String get exercisesEmptySubtitle =>
      'Luo omat ryhmät ja lisää liikkeitä aloittaaksesi.';

  @override
  String get allGroups => 'Kaikki';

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
    return 'Poistetaanko ryhmä \"$name\"? Ryhmän liikkeet säilyvät ilman ryhmää.';
  }

  @override
  String get groupNameLabel => 'Ryhmän nimi';

  @override
  String get groupNameHint => 'esim. Jalat, Yläkroppa, Keskivartalo';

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
  String get exerciseGroupLabel => 'Ryhmä';

  @override
  String get noGroupOption => 'Ei ryhmää';

  @override
  String get restSecondsLabel => 'Sarjatauko (sekuntia)';

  @override
  String get restSecondsHint => 'esim. 90';

  @override
  String get restSecondsInvalid => 'Anna kelvollinen sekuntimäärä.';

  @override
  String get notesLabel => 'Muistiinpanot';

  @override
  String get notesHint => 'Penkin säätö, ote, vinkit...';

  @override
  String restDurationShort(int seconds) {
    return '$seconds s tauko';
  }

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
}
