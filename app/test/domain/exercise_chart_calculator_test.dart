import 'package:flutter_test/flutter_test.dart';
import 'package:voima/domain/logic/exercise_chart_calculator.dart';
import 'package:voima/domain/models/exercise.dart';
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

    test('aggregates cardio duration (minutes) and distance (km) per session',
        () {
      final d1 = DateTime(2026, 12, 20);
      final d2 = DateTime(2026, 12, 22);
      final sessions = [
        ExerciseSessionHistory(
          sessionId: 2,
          sessionDate: d2,
          sets: [
            WorkoutSet(
              sessionId: 2,
              exerciseId: 10,
              exerciseOrder: 0,
              setNumber: 1,
              reps: 0,
              weightKg: 0,
              durationSeconds: 1500, // 25 min
              distanceKm: 5.0,
              performedAt: d2,
            ),
          ],
        ),
        ExerciseSessionHistory(
          sessionId: 1,
          sessionDate: d1,
          sets: [
            WorkoutSet(
              sessionId: 1,
              exerciseId: 10,
              exerciseOrder: 0,
              setNumber: 1,
              reps: 0,
              weightKg: 0,
              durationSeconds: 600, // 10 min
              distanceKm: 2.0,
              performedAt: d1,
            ),
            WorkoutSet(
              sessionId: 1,
              exerciseId: 10,
              exerciseOrder: 0,
              setNumber: 2,
              reps: 0,
              weightKg: 0,
              durationSeconds: 600, // 10 min
              distanceKm: 2.0,
              performedAt: d1,
            ),
          ],
        ),
      ];

      final series = ExerciseChartCalculator.build(
        sessions,
        metricType: ExerciseMetricType.cardio,
      );
      expect(series.isCardio, isTrue);
      expect(series.points.length, 2);
      expect(series.points[0].durationMinutes, 20.0);
      expect(series.points[0].distanceKm, 4.0);
      expect(series.points[1].durationMinutes, 25.0);
      expect(series.points[1].distanceKm, 5.0);

      final cardioStats = ExerciseChartCalculator.computeStats(sessions);
      expect(cardioStats.totalSets, 3);
      expect(cardioStats.totalDistanceKm, 9.0);
      expect(cardioStats.totalDurationSeconds, 2700);
    });

    test('computes lifetime best set and total sets for strength exercises',
        () {
      final d1 = DateTime(2026, 12, 10);
      final d2 = DateTime(2026, 12, 20);
      final sessions = [
        ExerciseSessionHistory(
          sessionId: 2,
          sessionDate: d2,
          sets: [
            makeSet(2, 10, 50.0, d2),
            makeSet(2, 6, 70.0, d2),
            makeSet(2, 8, 70.0, d2),
          ],
        ),
        ExerciseSessionHistory(
          sessionId: 1,
          sessionDate: d1,
          sets: [
            makeSet(1, 12, 60.0, d1),
          ],
        ),
      ];

      final stats = ExerciseChartCalculator.computeStats(sessions);
      expect(stats.totalSets, 4);
      expect(stats.maxWeightKg, 70.0);
      expect(stats.repsAtMaxWeight, 8);
      expect(stats.hasStrengthBest, isTrue);
    });
  });
}
