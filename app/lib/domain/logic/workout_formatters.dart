import 'package:voima/domain/models/workout_set.dart';

/// Pure Dart formatting helpers for workout dates, weights, and set summaries.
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

  /// Formats a compact summary of performed sets (e.g. `10×40 kg · 8×42.5 kg`).
  static String formatSetsCompact(List<WorkoutSet> sets) {
    return sets
        .map((s) => '${s.reps}×${formatWeight(s.weightKg)} kg')
        .join(' · ');
  }
}
