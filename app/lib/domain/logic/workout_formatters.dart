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

  /// Formats a compact summary of performed sets (e.g. `10×40 kg · 8×42.5 kg`).
  static String formatSetsCompact(List<WorkoutSet> sets) {
    return sets
        .map((s) => '${s.reps}×${formatWeight(s.weightKg)} kg')
        .join(' · ');
  }
}
