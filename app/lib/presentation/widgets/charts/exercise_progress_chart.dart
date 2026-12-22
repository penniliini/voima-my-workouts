// Dual-axis combo progress chart for a single exercise using fl_chart.
// Shows last 10 sessions by default (top-set reps as bars, max kg as line) with an expand view.

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/exercise_chart_calculator.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';

class ExerciseProgressChart extends StatelessWidget {
  const ExerciseProgressChart({
    super.key,
    required this.sessionsNewestFirst,
    this.metricType = ExerciseMetricType.strength,
    this.maxPoints = 10,
    this.allowExpand = true,
  });

  final List<ExerciseSessionHistory> sessionsNewestFirst;
  final ExerciseMetricType metricType;
  final int maxPoints;
  final bool allowExpand;

  void _openExpandedChart(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = ExerciseChartCalculator.build(
      sessionsNewestFirst,
      maxPoints: 200,
      metricType: metricType,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final chartWidth = math.max(
          MediaQuery.of(sheetContext).size.width - 48,
          series.points.length * 42.0,
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.chartTitle} (${series.points.length})',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _ChartLegend(l10n: l10n, isCardio: series.isCardio),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: SizedBox(
                  width: chartWidth,
                  height: 260,
                  child: _DualAxisChartCanvas(
                    series: series,
                    showEveryDateLabel: true,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final series = ExerciseChartCalculator.build(
      sessionsNewestFirst,
      maxPoints: maxPoints,
      metricType: metricType,
    );

    if (series.isEmpty) {
      return AppCard.banner(
        context: context,
        child: Row(
          children: [
            Icon(Icons.show_chart, color: colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.progressChartComingSoon,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.chartTitle, style: theme.textTheme.titleSmall),
                    Text(
                      l10n.chartLastSessions(series.points.length),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _ChartLegend(l10n: l10n, isCardio: series.isCardio),
              if (allowExpand) ...[
                const SizedBox(width: 4),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.chartExpandTooltip,
                  onPressed: () => _openExpandedChart(context),
                  icon: const Icon(Icons.open_in_full, size: 18),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 165,
            child: _DualAxisChartCanvas(
              series: series,
              showEveryDateLabel: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _DualAxisChartCanvas extends StatelessWidget {
  const _DualAxisChartCanvas({
    required this.series,
    required this.showEveryDateLabel,
  });

  final ExerciseChartSeries series;
  final bool showEveryDateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final barColor = colors.secondary.withValues(alpha: 0.45);
    final lineColor = colors.primary;
    final count = series.points.length;

    return Stack(
      children: [
        // Layer 1: Top-set reps bar chart (left axis + bottom dates)
        BarChart(
          BarChartData(
            maxY: series.maxRepsY,
            minY: 0,
            alignment: BarChartAlignment.spaceAround,
            barTouchData: BarTouchData(enabled: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: series.maxRepsY / 3,
              getDrawingHorizontalLine: (_) => FlLine(
                color: colors.outlineVariant.withValues(alpha: 0.4),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: series.maxRepsY / 3,
                  getTitlesWidget: (value, _) => Text(
                    value.round().toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 34,
                  getTitlesWidget: _emptyTitle,
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  getTitlesWidget: (value, _) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= count) {
                      return const SizedBox.shrink();
                    }
                    if (!showEveryDateLabel &&
                        count > 5 &&
                        idx.isOdd &&
                        idx != count - 1) {
                      return const SizedBox.shrink();
                    }
                    final d = series.points[idx].date.toLocal();
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${d.day}.${d.month}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < count; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: series.isCardio
                          ? series.points[i].durationMinutes
                          : series.points[i].topSetReps.toDouble(),
                      color: barColor,
                      width: showEveryDateLabel ? 16 : (count > 7 ? 12 : 16),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        // Layer 2: Max working weight (kg) line chart (right axis)
        LineChart(
          LineChartData(
            minX: -0.5,
            maxX: count - 0.5,
            minY: 0,
            maxY: series.maxWeightY,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            lineTouchData: const LineTouchData(enabled: true),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: const AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  getTitlesWidget: _emptyTitle,
                ),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: _emptyTitle,
                ),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 34,
                  interval: series.maxWeightY / 2,
                  getTitlesWidget: (value, _) => Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      '${value.round()}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: lineColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var i = 0; i < count; i++)
                    FlSpot(
                      i.toDouble(),
                      series.isCardio
                          ? series.points[i].distanceKm
                          : series.points[i].maxWeightKg,
                    ),
                ],
                isCurved: true,
                preventCurveOverShooting: true,
                color: lineColor,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 3.5,
                    color: lineColor,
                    strokeWidth: 1.5,
                    strokeColor: colors.surface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _emptyTitle(double value, TitleMeta meta) =>
      const SizedBox.shrink();
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({
    required this.l10n,
    required this.isCardio,
  });

  final AppLocalizations l10n;
  final bool isCardio;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final barColor = colors.secondary.withValues(alpha: 0.45);
    final lineColor = colors.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendChip(
          color: barColor,
          label: isCardio ? l10n.chartLegendDuration : l10n.chartLegendReps,
        ),
        const SizedBox(width: 10),
        _LegendChip(
          color: lineColor,
          label: isCardio ? l10n.chartLegendDistance : l10n.chartLegendWeight,
          isLine: true,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.color,
    required this.label,
    this.isLine = false,
  });

  final Color color;
  final String label;
  final bool isLine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: isLine ? 3 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
