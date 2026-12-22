// Pure Dart formatting and conversion utilities for weights, dates, rest timers,
// and compact set summaries. Kept UI-independent for straightforward unit testing.

import 'package:voima/domain/models/workout_set.dart';

class WorkoutFormatters {
  WorkoutFormatters._();

  /// Formats a weight in kg without trailing `.0` (e.g. `40.0` -> `40`, `42.5` -> `42.5`).
  static String formatWeight(double weightKg) {
    if (weightKg == weightKg.truncateToDouble()) {
      return weightKg.toInt().toString();
    }
    return weightKg.toStringAsFixed(1);
  }

  /// Formats a [DateTime] as `DD.MM.YYYY`.
  static String formatDate(DateTime date) {
    final local = date.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d.$m.${local.year}';
  }

  /// Formats a [DateTime] as `HH:MM`.
  static String formatTime(DateTime date) {
    final local = date.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$h:$min';
  }

  /// Formats an optional planned rep range (e.g. `8–12`, `10`, or null if unset).
  static String? formatRepRange(int? minReps, int? maxReps) {
    if (minReps == null && maxReps == null) return null;
    if (minReps != null && maxReps != null) {
      if (minReps == maxReps) return '$minReps';
      return '$minReps–$maxReps';
    }
    return '${minReps ?? maxReps}';
  }

  /// Calculates non-negative workout duration in whole minutes.
  static int durationInMinutes(DateTime startedAt, DateTime finishedAt) {
    final diff = finishedAt.difference(startedAt).inMinutes;
    return diff < 0 ? 0 : diff;
  }

  /// Splits total [restSeconds] into whole minutes and remaining seconds (0–59).
  static ({int minutes, int seconds}) splitRestSeconds(int restSeconds) {
    if (restSeconds <= 0) return (minutes: 0, seconds: 0);
    return (minutes: restSeconds ~/ 60, seconds: restSeconds % 60);
  }

  /// Converts user-entered [minutes] and [seconds] to total seconds,
  /// returning null if both inputs are empty/null or sum to zero.
  static int? toTotalRestSeconds({int? minutes, int? seconds}) {
    if (minutes == null && seconds == null) return null;
    final total = (minutes ?? 0) * 60 + (seconds ?? 0);
    return total > 0 ? total : null;
  }

  /// Formats [restSeconds] in human-readable form (e.g. `45 s`, `2 min`, `1 min 30 s`).
  static String formatRestDuration(
    int restSeconds, {
    String minUnit = 'min',
    String secUnit = 's',
  }) {
    final parts = splitRestSeconds(restSeconds);
    if (parts.minutes > 0 && parts.seconds > 0) {
      return '${parts.minutes} $minUnit ${parts.seconds} $secUnit';
    }
    if (parts.minutes > 0) {
      return '${parts.minutes} $minUnit';
    }
    return '${parts.seconds} $secUnit';
  }

  /// Formats a distance in km without trailing zeros (e.g. `5.0` -> `5`, `0.50` -> `0.5`, `5.25` -> `5.25`).
  static String formatDistance(double distanceKm) {
    if (distanceKm == distanceKm.truncateToDouble()) {
      return distanceKm.toInt().toString();
    }
    final fixed = distanceKm.toStringAsFixed(2);
    return fixed.endsWith('0') ? fixed.substring(0, fixed.length - 1) : fixed;
  }

  /// Formats [totalSeconds] as `MM:SS` (or `H:MM:SS` when >= 1 hour).
  static String formatClockDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0:00';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final secStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final minStr = minutes.toString().padLeft(2, '0');
      return '$hours:$minStr:$secStr';
    }
    return '$minutes:$secStr';
  }

  /// Calculates average pace formatted as `M:SS /km`, or null if distance/duration <= 0.
  static String? formatPace(int durationSeconds, double? distanceKm) {
    if (durationSeconds <= 0 || distanceKm == null || distanceKm <= 0) {
      return null;
    }
    final secPerKm = (durationSeconds / distanceKm).round();
    return '${formatClockDuration(secPerKm)} /km';
  }

  /// Formats a single performed set for display (strength or cardio/time).
  static String formatSetSummary(WorkoutSet set) {
    if (set.isCardioEntry) {
      final duration = formatClockDuration(set.durationSeconds!);
      final distance = set.distanceKm;
      if (distance != null && distance > 0) {
        final pace = formatPace(set.durationSeconds!, distance);
        final base = '$duration · ${formatDistance(distance)} km';
        return pace != null ? '$base ($pace)' : base;
      }
      return duration;
    }
    return '${set.reps} × ${formatWeight(set.weightKg)} kg';
  }

  /// Formats a compact summary of performed sets (e.g. `10 × 40 kg · 8 × 42.5 kg` or `20:00 · 5 km`).
  static String formatSetsCompact(List<WorkoutSet> sets) {
    return sets.map(formatSetSummary).join(' · ');
  }
}
