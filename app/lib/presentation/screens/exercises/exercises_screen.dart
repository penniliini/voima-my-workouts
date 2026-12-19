import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_detail_screen.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/screens/exercises/group_form_dialog.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';

/// Manages user-defined exercise groups and the exercise library.
class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  Future<void> _showGroupOptions(
    BuildContext context,
    ExerciseGroup group,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.editGroup),
              onTap: () => Navigator.of(sheetContext).pop('edit'),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(sheetContext).colorScheme.error,
              ),
              title: Text(l10n.deleteGroup),
              onTap: () => Navigator.of(sheetContext).pop('delete'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    if (action == 'edit') {
      await GroupFormDialog.show(context, existingGroup: group);
    } else if (action == 'delete') {
      final confirmed = await ConfirmDialog.show(
        context: context,
        title: l10n.deleteGroup,
        message: l10n.deleteGroupConfirm(group.name),
        confirmLabel: l10n.delete,
        cancelLabel: l10n.cancel,
        isDestructive: true,
      );
      if (confirmed && context.mounted) {
        await context.read<ExerciseProvider>().deleteGroup(group.id!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final exercises = provider.filteredExercises;
    final hasUngrouped = provider.allExercises.any((e) => e.groupId == null);

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(l10n.allGroups),
                  selected: provider.selectedGroupId == null,
                  onSelected: (_) => provider.selectGroup(null),
                ),
              ),
              ...provider.groups.map(
                (group) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onLongPress: () => _showGroupOptions(context, group),
                    child: FilterChip(
                      label: Text(group.name),
                      selected: provider.selectedGroupId == group.id,
                      onSelected: (_) => provider.selectGroup(group.id),
                    ),
                  ),
                ),
              ),
              if (hasUngrouped)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(l10n.ungrouped),
                    selected: provider.selectedGroupId ==
                        ExerciseProvider.ungroupedFilterId,
                    onSelected: (_) =>
                        provider.selectGroup(ExerciseProvider.ungroupedFilterId),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: Text(l10n.addGroup),
                onPressed: () => GroupFormDialog.show(context),
              ),
            ],
          ),
        ),
        Expanded(
          child: exercises.isEmpty
              ? EmptyStateView(
                  icon: Icons.category_outlined,
                  title: l10n.exercisesTitle,
                  subtitle: l10n.exercisesEmptySubtitle,
                  action: FilledButton.icon(
                    onPressed: () => ExerciseFormSheet.show(
                      context,
                      initialGroupId: provider.selectedGroupId,
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addExercise),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: exercises.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _ExerciseCard(
                    exercise: exercises[index],
                  ),
                ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final theme = Theme.of(context);
    final groupName = provider.groupNameFor(exercise.groupId);
    final latestSets = provider.latestSetsFor(exercise.id!);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ExerciseDetailScreen(exerciseId: exercise.id!),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (exercise.restSeconds != null)
                    Text(
                      l10n.restDurationShort(exercise.restSeconds!),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              if (groupName != null) ...[
                const SizedBox(height: 4),
                Text(
                  groupName,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (latestSets.isEmpty)
                Text(
                  l10n.noHistoryYet,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Text(
                  '${l10n.latestPerformanceLabel}: '
                  '${WorkoutFormatters.formatDate(latestSets.first.performedAt)} · '
                  '${l10n.setsCountSummary(latestSets.length)} · '
                  '${WorkoutFormatters.formatSetsCompact(latestSets)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
