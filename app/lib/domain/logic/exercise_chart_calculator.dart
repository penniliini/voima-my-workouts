// Pure Dart aggregator converting ExerciseSessionHistory entries into
// chronological chart points (top-set reps + max working weight kg) and Y-axis bounds.

import 'dart:math' as math;

import 'package:voima/domain/models/exercise_session_history.dart';

class ExerciseChartPoint {
  const ExerciseChartPoint({
    required this.date,
    required this.topSetReps,
    required this.maxWeightKg,
  });

  final DateTime date;

  /// Best rep count achieved at [maxWeightKg] in this session (unaffected by warm-ups).
  final int topSetReps;
  final double maxWeightKg;
}

class ExerciseChartSeries {
  const ExerciseChartSeries({
    required this.points,
    required this.maxRepsY,
    required this.maxWeightY,
  });

  final List<ExerciseChartPoint> points;
  final double maxRepsY;
  final double maxWeightY;

  bool get isEmpty => points.isEmpty;
}

class ExerciseChartCalculator {
  ExerciseChartCalculator._();

  /// Builds a chronological (left-to-right) chart series from newest-first [sessions].
  /// Defaults to the last 10 sessions for clean mobile readability.
  static ExerciseChartSeries build(
    List<ExerciseSessionHistory> sessionsNewestFirst, {
    int maxPoints = 10,
  }) {
    final limited = sessionsNewestFirst
        .where((s) => s.sets.isNotEmpty)
        .take(maxPoints)
        .toList()
        .reversed;

    final points = <ExerciseChartPoint>[];
    var peakReps = 0;
    var peakWeight = 0.0;

    for (final session in limited) {
      var maxWeight = 0.0;
      for (final s in session.sets) {
        if (s.weightKg > maxWeight) {
          maxWeight = s.weightKg;
        }
      }

      // Take the highest rep count performed at the session's top working weight.
      var topReps = 0;
      for (final s in session.sets) {
        if (s.weightKg == maxWeight && s.reps > topReps) {
          topReps = s.reps;
        }
      }

      if (topReps > peakReps) peakReps = topReps;
      if (maxWeight > peakWeight) peakWeight = maxWeight;

      points.add(
        ExerciseChartPoint(
          date: session.sessionDate,
          topSetReps: topReps,
          maxWeightKg: maxWeight,
        ),
      );
    }

    return ExerciseChartSeries(
      points: points,
      maxRepsY: _roundUpCeiling(peakReps.toDouble(), step: 5, minimum: 15),
      maxWeightY: _roundUpCeiling(peakWeight, step: 10, minimum: 10),
    );
  }

  static double _roundUpCeiling(
    double value, {
    required double step,
    required double minimum,
  }) {
    if (value <= 0) return minimum;
    final padded = value * 1.15;
    return math.max(minimum, (padded / step).ceil() * step);
  }
}
