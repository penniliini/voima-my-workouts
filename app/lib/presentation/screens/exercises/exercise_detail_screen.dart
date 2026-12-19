import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';

/// Detail view for a single [Exercise], showing metadata, latest performance,
/// progress chart placeholder, and full chronological set history.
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
  late Future<List<WorkoutSet>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture =
        context.read<ExerciseProvider>().getExerciseHistory(widget.exerciseId);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final exercise = provider.allExercises
        .where((e) => e.id == widget.exerciseId)
        .firstOrNull;

    if (exercise == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final groupName = provider.groupNameFor(exercise.groupId) ?? l10n.ungrouped;
    final latestSets = provider.latestSetsFor(exercise.id!);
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.category_outlined, size: 18),
                label: Text(groupName),
              ),
              if (exercise.restSeconds != null)
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 18),
                  label: Text(l10n.restDurationShort(exercise.restSeconds!)),
                ),
            ],
          ),
          if (exercise.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.notesLabel, style: theme.textTheme.labelLarge),
                    const SizedBox(height: 6),
                    Text(exercise.notes, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.latestPerformanceLabel,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (latestSets.isEmpty)
                    Text(
                      l10n.noHistoryYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else ...[
                    Text(
                      '${WorkoutFormatters.formatDate(latestSets.first.performedAt)} · ${l10n.setsCountSummary(latestSets.length)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      WorkoutFormatters.formatSetsCompact(latestSets),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.show_chart,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.progressChartComingSoon,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.exerciseHistoryTitle,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<WorkoutSet>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              final sets = snapshot.data ?? const [];
              if (sets.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.noHistoryYet,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return Column(
                children: sets.reversed
                    .map(
                      (s) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${s.reps} × ${WorkoutFormatters.formatWeight(s.weightKg)} kg',
                        ),
                        subtitle: Text(
                          WorkoutFormatters.formatDate(s.performedAt),
                        ),
                        trailing: Text('#${s.setNumber}'),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
