import 'package:flutter_test/flutter_test.dart';
import 'package:voima/domain/logic/exercise_chart_calculator.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/workout_set.dart';

void main() {
  WorkoutSet makeSet(int sessionId, int reps, double kg, DateTime dt) {
    return WorkoutSet(
      sessionId: sessionId,
      exerciseId: 1,
      exerciseOrder: 0,
      setNumber: 1,
      reps: reps,
      weightKg: kg,
      performedAt: dt,
    );
  }

  group('ExerciseChartCalculator', () {
    test('returns empty series when no sessions exist', () {
      final series = ExerciseChartCalculator.build(const []);
      expect(series.isEmpty, isTrue);
      expect(series.maxRepsY, 15);
      expect(series.maxWeightY, 10);
    });

    test('uses top-set reps (ignoring warm-ups) and max weight in chronological order',
        () {
      final older = DateTime(2025, 1, 10);
      final newer = DateTime(2025, 1, 20);

      // Input is newest-first (as returned by WorkoutRepository)
      final sessions = [
        ExerciseSessionHistory(
          sessionId: 2,
          sessionDate: newer,
          sets: [
            makeSet(2, 12, 20.0, newer), // warm-up bar
            makeSet(2, 8, 50.0, newer), // warm-up
            makeSet(2, 6, 65.0, newer), // top working set
            makeSet(2, 5, 65.0, newer),
          ],
        ),
        ExerciseSessionHistory(
          sessionId: 1,
          sessionDate: older,
          sets: [
            makeSet(1, 10, 50.0, older),
            makeSet(1, 10, 55.0, older),
            makeSet(1, 9, 55.0, older),
          ],
        ),
      ];

      final series = ExerciseChartCalculator.build(sessions);
      expect(series.points.length, 2);

      // Index 0 = older (10 reps @ 55 kg), Index 1 = newer (6 reps @ 65 kg)
      expect(series.points[0].date, older);
      expect(series.points[0].topSetReps, 10);
      expect(series.points[0].maxWeightKg, 55.0);

      expect(series.points[1].date, newer);
      expect(series.points[1].topSetReps, 6);
      expect(series.points[1].maxWeightKg, 65.0);
    });

    test('defaults to last 10 sessions for clean mobile view', () {
      final sessions = List.generate(15, (i) {
        final d = DateTime(2025, 5, 20 - i);
        return ExerciseSessionHistory(
          sessionId: 15 - i,
          sessionDate: d,
          sets: [makeSet(15 - i, 8, 40.0 + (15 - i), d)],
        );
      });

      final series = ExerciseChartCalculator.build(sessions);
      expect(series.points.length, 10);
      expect(series.points.last.date, DateTime(2025, 5, 20));
    });
  });
}
