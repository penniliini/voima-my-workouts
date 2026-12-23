// Pure Dart aggregator converting ExerciseSessionHistory entries into
// chronological chart points for both strength (reps + kg) and cardio (min + km).

import 'dart:math' as math;

import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_session_history.dart';

class ExerciseChartPoint {
  const ExerciseChartPoint({
    required this.date,
    required this.topSetReps,
    required this.maxWeightKg,
    this.durationMinutes = 0,
    this.distanceKm = 0,
  });

  final DateTime date;

  /// Best rep count achieved at [maxWeightKg] in this session (strength).
  final int topSetReps;
  final double maxWeightKg;

  /// Total duration in minutes for this session (cardio/time).
  final double durationMinutes;

  /// Total distance in km for this session (cardio/time).
  final double distanceKm;
}

class ExerciseChartSeries {
  const ExerciseChartSeries({
    required this.points,
    required this.maxRepsY,
    required this.maxWeightY,
    this.metricType = ExerciseMetricType.strength,
  });

  final List<ExerciseChartPoint> points;
  final double maxRepsY;
  final double maxWeightY;
  final ExerciseMetricType metricType;

  bool get isEmpty => points.isEmpty;
  bool get isCardio => metricType == ExerciseMetricType.cardio;
}

/// All-time summary statistics for a single exercise across completed sessions.
class ExerciseLifetimeStats {
  const ExerciseLifetimeStats({
    required this.totalSets,
    required this.maxWeightKg,
    required this.repsAtMaxWeight,
    required this.totalDistanceKm,
    required this.totalDurationSeconds,
  });

  final int totalSets;
  final double maxWeightKg;
  final int repsAtMaxWeight;
  final double totalDistanceKm;
  final int totalDurationSeconds;

  bool get hasStrengthBest => totalSets > 0 && repsAtMaxWeight > 0;
}

class ExerciseChartCalculator {
  ExerciseChartCalculator._();

  /// Computes all-time summary statistics across all completed [sessions].
  static ExerciseLifetimeStats computeStats(
    List<ExerciseSessionHistory> sessions,
  ) {
    var totalSets = 0;
    var maxWeight = 0.0;
    var repsAtMax = 0;
    var totalDistance = 0.0;
    var totalDuration = 0;

    for (final session in sessions) {
      for (final s in session.sets) {
        totalSets++;
        totalDistance += s.distanceKm ?? 0.0;
        totalDuration += s.durationSeconds ?? 0;

        if (s.reps > 0) {
          if (s.weightKg > maxWeight) {
            maxWeight = s.weightKg;
            repsAtMax = s.reps;
          } else if (s.weightKg == maxWeight && s.reps > repsAtMax) {
            repsAtMax = s.reps;
          }
        }
      }
    }

    return ExerciseLifetimeStats(
      totalSets: totalSets,
      maxWeightKg: maxWeight,
      repsAtMaxWeight: repsAtMax,
      totalDistanceKm: totalDistance,
      totalDurationSeconds: totalDuration,
    );
  }

  /// Builds a chronological (left-to-right) chart series from newest-first [sessions].
  /// Defaults to the last 10 sessions for clean mobile readability.
  static ExerciseChartSeries build(
    List<ExerciseSessionHistory> sessionsNewestFirst, {
    int maxPoints = 10,
    ExerciseMetricType metricType = ExerciseMetricType.strength,
  }) {
    final limited = sessionsNewestFirst
        .where((s) => s.sets.isNotEmpty)
        .take(maxPoints)
        .toList()
        .reversed;

    final points = <ExerciseChartPoint>[];
    if (metricType == ExerciseMetricType.cardio) {
      var peakMinutes = 0.0;
      var peakDistance = 0.0;

      for (final session in limited) {
        var totalSeconds = 0;
        var totalDistance = 0.0;
        for (final s in session.sets) {
          totalSeconds += s.durationSeconds ?? 0;
          totalDistance += s.distanceKm ?? 0.0;
        }
        final minutes = totalSeconds / 60.0;
        if (minutes > peakMinutes) peakMinutes = minutes;
        if (totalDistance > peakDistance) peakDistance = totalDistance;

        points.add(
          ExerciseChartPoint(
            date: session.sessionDate,
            topSetReps: 0,
            maxWeightKg: 0,
            durationMinutes: minutes,
            distanceKm: totalDistance,
          ),
        );
      }

      return ExerciseChartSeries(
        points: points,
        maxRepsY: _roundUpCeiling(peakMinutes, step: 5, minimum: 15),
        maxWeightY: _roundUpCeiling(peakDistance, step: 1, minimum: 5),
        metricType: metricType,
      );
    }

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
      metricType: metricType,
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
