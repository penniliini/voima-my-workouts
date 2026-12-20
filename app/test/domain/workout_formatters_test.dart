import 'package:flutter_test/flutter_test.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_set.dart';

void main() {
  group('WorkoutFormatters', () {
    test('formatWeight omits trailing .0 for whole numbers', () {
      expect(WorkoutFormatters.formatWeight(40.0), '40');
      expect(WorkoutFormatters.formatWeight(42.5), '42.5');
      expect(WorkoutFormatters.formatWeight(0.0), '0');
    });

    test('formatDate formats DD.MM.YYYY with leading zeros', () {
      expect(
        WorkoutFormatters.formatDate(DateTime(2026, 3, 5)),
        '05.03.2026',
      );
    });

    test('splitRestSeconds and toTotalRestSeconds convert cleanly', () {
      expect(
        WorkoutFormatters.splitRestSeconds(150),
        (minutes: 2, seconds: 30),
      );
      expect(
        WorkoutFormatters.splitRestSeconds(60),
        (minutes: 1, seconds: 0),
      );
      expect(
        WorkoutFormatters.splitRestSeconds(45),
        (minutes: 0, seconds: 45),
      );
      expect(
        WorkoutFormatters.toTotalRestSeconds(minutes: 2, seconds: 30),
        150,
      );
      expect(
        WorkoutFormatters.toTotalRestSeconds(minutes: null, seconds: 45),
        45,
      );
      expect(
        WorkoutFormatters.toTotalRestSeconds(minutes: null, seconds: null),
        isNull,
      );
      expect(
        WorkoutFormatters.toTotalRestSeconds(minutes: 0, seconds: 0),
        isNull,
      );
    });

    test('formatRestDuration prints minutes and seconds cleanly', () {
      expect(WorkoutFormatters.formatRestDuration(45), '45 s');
      expect(WorkoutFormatters.formatRestDuration(120), '2 min');
      expect(WorkoutFormatters.formatRestDuration(150), '2 min 30 s');
    });

    test('formatSetsCompact joins reps and weights cleanly', () {
      final t = DateTime(2026, 12, 19);
      final sets = [
        WorkoutSet(
          sessionId: 1,
          exerciseId: 1,
          exerciseOrder: 0,
          setNumber: 1,
          reps: 10,
          weightKg: 40.0,
          performedAt: t,
        ),
        WorkoutSet(
          sessionId: 1,
          exerciseId: 1,
          exerciseOrder: 0,
          setNumber: 2,
          reps: 8,
          weightKg: 42.5,
          performedAt: t,
        ),
      ];
      expect(
        WorkoutFormatters.formatSetsCompact(sets),
        '10×40 kg · 8×42.5 kg',
      );
    });
  });
}
