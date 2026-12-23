// Detail screen for a single exercise displaying groups, rest timer, notes,
// a dedicated progress chart slot, and an independently scrollable session history grid.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/exercise_chart_calculator.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/charts/exercise_progress_chart.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_page_container.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';
import 'package:voima/presentation/widgets/common/exercise_session_card.dart';

class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  final int exerciseId;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  static const int _recentGridLimit = 8;
  late Future<List<ExerciseSessionHistory>> _sessionsFuture;

  @override
  void initState() {
    super.initState();
    _sessionsFuture = context
        .read<ExerciseProvider>()
        .getExerciseSessionHistory(widget.exerciseId, limit: 10000);
  }

  Future<void> _deleteExercise(Exercise exercise) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.deleteExercise,
      message: l10n.deleteExerciseConfirm(exercise.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<ExerciseProvider>().deleteExercise(exercise.id!);
    if (mounted) Navigator.of(context).pop();
  }

  void _openAllSessionsSheet(List<ExerciseSessionHistory> sessions) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                l10n.allSessionsTitle,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  return AppCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      title: Text(
                        WorkoutFormatters.formatDate(session.sessionDate),
                      ),
                      subtitle: Text(
                        l10n.setsCountSummary(session.sets.length),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: session.sets
                          .map(
                            (s) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                '#${s.setNumber}  ${WorkoutFormatters.formatSetSummary(s)}',
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final exercise = provider.exerciseById(widget.exerciseId);

    if (exercise == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final groupNames = provider.groupNamesFor(exercise.groupIds);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            onPressed: () => ExerciseFormSheet.show(
              context,
              existingExercise: exercise,
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.delete,
            onPressed: () => _deleteExercise(exercise),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: AppPageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (groupNames.isEmpty)
                  Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(l10n.ungrouped),
                  )
                else
                  ...groupNames.map(
                    (name) => Chip(
                      avatar: const Icon(Icons.category_outlined, size: 18),
                      label: Text(name),
                    ),
                  ),
                if (exercise.isCardio)
                  Chip(
                    avatar: const Icon(Icons.directions_run, size: 18),
                    label: Text(l10n.metricCardio),
                  ),
                if (exercise.restSeconds != null)
                  Chip(
                    avatar: const Icon(Icons.timer_outlined, size: 18),
                    label: Text(
                      l10n.restBadge(
                        WorkoutFormatters.formatRestDuration(
                          exercise.restSeconds!,
                          minUnit: l10n.restMinUnit,
                          secUnit: l10n.restSecUnit,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (exercise.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.notesLabel, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(exercise.notes, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<ExerciseSessionHistory>>(
                future: _sessionsFuture,
                builder: (context, snapshot) {
                  final allSessions = snapshot.data ?? const [];
                  final recentEight =
                      allSessions.take(_recentGridLimit).toList();
                  final stats = ExerciseChartCalculator.computeStats(
                    allSessions,
                  );

                  final primaryLabel = exercise.isCardio
                      ? l10n.statTotalDistance
                      : l10n.statMaxSet;
                  final primaryValue = exercise.isCardio
                      ? '${WorkoutFormatters.formatDistance(stats.totalDistanceKm)} km'
                      : (stats.hasStrengthBest
                          ? '${WorkoutFormatters.formatWeight(stats.maxWeightKg)} kg × ${stats.repsAtMaxWeight}'
                          : '—');
                  final secondaryLabel = exercise.isCardio
                      ? l10n.statTotalEntries
                      : l10n.statTotalSets;
                  final secondaryValue = '${stats.totalSets}';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    primaryLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    primaryValue,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    secondaryLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    secondaryValue,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ExerciseProgressChart(
                        sessionsNewestFirst: allSessions,
                        metricType: exercise.metricType,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.exerciseHistoryTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          if (allSessions.length > _recentGridLimit)
                            TextButton(
                              onPressed: () =>
                                  _openAllSessionsSheet(allSessions),
                              child: Text(
                                l10n.showMoreHistory(allSessions.length),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: recentEight.isEmpty
                            ? Center(
                                child: Text(
                                  l10n.noHistoryYet,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                itemCount: (recentEight.length / 2).ceil(),
                                itemBuilder: (context, rowIndex) {
                                  final leftIdx = rowIndex * 2;
                                  final rightIdx = leftIdx + 1;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: ExerciseSessionCard(
                                            session: recentEight[leftIdx],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: rightIdx < recentEight.length
                                              ? ExerciseSessionCard(
                                                  session:
                                                      recentEight[rightIdx],
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
