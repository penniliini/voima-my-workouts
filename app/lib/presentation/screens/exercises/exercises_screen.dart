// Renders the Exercises tab showing exercises ordered by frequency
// with a shared dropdown filter for user-defined exercise groups.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_detail_screen.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';
import 'package:voima/presentation/widgets/common/group_filter_dropdown.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final exercises = provider.filteredExercises;
    final hasUngrouped = provider.allExercises.any((e) => e.groupIds.isEmpty);

    return Column(
      children: [
        if (provider.groups.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: GroupFilterDropdown(
              groups: provider.groups,
              selectedGroupId: provider.selectedGroupId,
              ungroupedValue: ExerciseProvider.ungroupedFilterId,
              includeUngrouped: hasUngrouped,
              onChanged: provider.selectGroup,
            ),
          ),
        Expanded(
          child: exercises.isEmpty
              ? EmptyStateView(
                  icon: Icons.category_outlined,
                  title: l10n.exercisesTitle,
                  subtitle: l10n.exercisesEmptySubtitle,
                  action: AppButton(
                    label: l10n.addExercise,
                    icon: Icons.add,
                    isFullWidth: false,
                    onPressed: () => ExerciseFormSheet.show(
                      context,
                      initialGroupId: provider.selectedGroupId,
                    ),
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
    final groupNames = provider.groupNamesFor(exercise.groupIds);
    final latestSets = provider.latestSetsFor(exercise.id!);

    return AppCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ExerciseDetailScreen(exerciseId: exercise.id!),
          ),
        );
      },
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
                  l10n.restBadge(
                    WorkoutFormatters.formatRestDuration(
                      exercise.restSeconds!,
                      minUnit: l10n.restMinUnit,
                      secUnit: l10n.restSecUnit,
                    ),
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (groupNames.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              groupNames.join(' · '),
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
    );
  }
}
