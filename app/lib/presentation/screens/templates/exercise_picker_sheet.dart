// Modal picker for selecting exercises into a template or active workout.
// Reuses ExerciseFilterBar (search + group dropdown) and supports repeated circuit exercises.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/exercise_filter_bar.dart';

class ExercisePickerSheet extends StatefulWidget {
  const ExercisePickerSheet({
    super.key,
    this.existingCounts = const {},
  });

  /// Optional map of exerciseId -> count already present in the template/workout.
  final Map<int, int> existingCounts;

  /// Returns newly selected exercise IDs, or null if cancelled.
  static Future<List<int>?> show(
    BuildContext context, {
    Map<int, int> existingCounts = const {},
  }) {
    return showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExercisePickerSheet(existingCounts: existingCounts),
    );
  }

  @override
  State<ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<ExercisePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  int? _filterGroupId;
  final List<int> _pickedIds = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createNewExercise() async {
    final created = await ExerciseFormSheet.show(
      context,
      initialGroupId: _filterGroupId,
    );
    if (created?.id != null && mounted) {
      setState(() => _pickedIds.add(created!.id!));
    }
  }

  void _toggleSelection(Exercise exercise) {
    final id = exercise.id!;
    setState(() {
      if (_pickedIds.contains(id)) {
        _pickedIds.remove(id);
      } else {
        _pickedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final provider = context.watch<ExerciseProvider>();
    final exercises = provider.filterExercises(
      groupId: _filterGroupId,
      query: _query,
    );
    final hasUngrouped = provider.allExercises.any((e) => e.groupIds.isEmpty);

    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.pickExercises,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton.icon(
                  onPressed: _createNewExercise,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.addExercise),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ExerciseFilterBar(
              searchController: _searchController,
              query: _query,
              onQueryChanged: (value) => setState(() => _query = value),
              groups: provider.groups,
              selectedGroupId: _filterGroupId,
              ungroupedValue: ExerciseProvider.ungroupedFilterId,
              includeUngrouped: hasUngrouped,
              onGroupChanged: (value) => setState(() => _filterGroupId = value),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: exercises.isEmpty
                  ? Center(
                      child: Text(
                        l10n.exercisesEmptySubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: exercises.length,
                      itemBuilder: (context, index) {
                        final exercise = exercises[index];
                        final id = exercise.id!;
                        final existingCount = widget.existingCounts[id] ?? 0;
                        final isPicked = _pickedIds.contains(id);
                        final groupNames =
                            provider.groupNamesFor(exercise.groupIds);

                        return CheckboxListTile(
                          value: isPicked,
                          title: Row(
                            children: [
                              Expanded(child: Text(exercise.name)),
                              if (existingCount > 0)
                                Text(
                                  '×$existingCount',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                            ],
                          ),
                          subtitle: groupNames.isNotEmpty
                              ? Text(groupNames.join(' · '))
                              : null,
                          onChanged: (_) => _toggleSelection(exercise),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.done,
              onPressed: () => Navigator.of(context).pop(_pickedIds),
            ),
          ],
        ),
      ),
    );
  }
}
