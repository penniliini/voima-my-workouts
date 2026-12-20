// Modal picker for selecting exercises into a template or active workout.
// Filters by user-defined groups and preserves frequency-first exercise order.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_form_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/group_filter_dropdown.dart';

class ExercisePickerSheet extends StatefulWidget {
  const ExercisePickerSheet({
    super.key,
    required this.alreadySelectedIds,
  });

  final Set<int> alreadySelectedIds;

  /// Returns newly selected exercise IDs, or null if cancelled.
  static Future<List<int>?> show(
    BuildContext context, {
    required Set<int> alreadySelectedIds,
  }) {
    return showModalBottomSheet<List<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExercisePickerSheet(
        alreadySelectedIds: alreadySelectedIds,
      ),
    );
  }

  @override
  State<ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<ExercisePickerSheet> {
  int? _filterGroupId;
  final List<int> _pickedIds = [];

  Future<void> _createNewExercise() async {
    final created = await ExerciseFormSheet.show(
      context,
      initialGroupId: _filterGroupId,
    );
    if (created?.id != null && mounted) {
      setState(() {
        if (!_pickedIds.contains(created!.id!)) {
          _pickedIds.add(created.id!);
        }
      });
    }
  }

  void _toggleSelection(Exercise exercise) {
    final id = exercise.id!;
    if (widget.alreadySelectedIds.contains(id)) return;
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
    final exercises = provider.filterByGroup(_filterGroupId);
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
            if (provider.groups.isNotEmpty) ...[
              const SizedBox(height: 12),
              GroupFilterDropdown(
                groups: provider.groups,
                selectedGroupId: _filterGroupId,
                ungroupedValue: ExerciseProvider.ungroupedFilterId,
                includeUngrouped: hasUngrouped,
                onChanged: (value) => setState(() => _filterGroupId = value),
              ),
            ],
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
                        final isAlreadyIn =
                            widget.alreadySelectedIds.contains(id);
                        final isPicked = _pickedIds.contains(id);
                        final groupNames =
                            provider.groupNamesFor(exercise.groupIds);

                        return CheckboxListTile(
                          value: isAlreadyIn || isPicked,
                          enabled: !isAlreadyIn,
                          title: Text(exercise.name),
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
