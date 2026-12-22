// Renders the Exercises tab showing exercises ordered by frequency
// with a shared search and user-defined group filter bar.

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
import 'package:voima/presentation/widgets/common/app_page_container.dart';
import 'package:voima/presentation/widgets/common/empty_state_view.dart';
import 'package:voima/presentation/widgets/common/exercise_filter_bar.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ExerciseProvider>();
    final exercises = provider.filterExercises(
      groupId: provider.selectedGroupId,
      query: _query,
    );
    final hasAnyExercises = provider.allExercises.isNotEmpty;
    final hasUngrouped = provider.allExercises.any((e) => e.groupIds.isEmpty);

    return AppPageContainer(
      header: hasAnyExercises
          ? ExerciseFilterBar(
              searchController: _searchController,
              query: _query,
              onQueryChanged: (value) => setState(() => _query = value),
              groups: provider.groups,
              selectedGroupId: provider.selectedGroupId,
              ungroupedValue: ExerciseProvider.ungroupedFilterId,
              includeUngrouped: hasUngrouped,
              onGroupChanged: provider.selectGroup,
            )
          : null,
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
              padding: const EdgeInsets.only(bottom: 72),
              itemCount: exercises.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _ExerciseCard(
                exercise: exercises[index],
              ),
            ),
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
