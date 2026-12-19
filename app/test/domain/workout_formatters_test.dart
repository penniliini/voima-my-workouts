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
