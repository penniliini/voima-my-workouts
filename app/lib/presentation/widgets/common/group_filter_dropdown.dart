// Shared compact dropdown for filtering exercises by user-defined groups.
// Reused in both ExercisesScreen and ExercisePickerSheet; inherits AppTheme borders.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/l10n/app_localizations.dart';

/// Shared compact dropdown for filtering exercises by user-defined groups.
///
/// Uses [ungroupedValue] as a sentinel for exercises with no assigned group.
class GroupFilterDropdown extends StatelessWidget {
  const GroupFilterDropdown({
    super.key,
    required this.groups,
    required this.selectedGroupId,
    required this.onChanged,
    this.ungroupedValue = -1,
    this.includeUngrouped = true,
  });

  final List<ExerciseGroup> groups;
  final int? selectedGroupId;
  final ValueChanged<int?> onChanged;
  final int ungroupedValue;
  final bool includeUngrouped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final validSelection = selectedGroupId == null ||
            (includeUngrouped && selectedGroupId == ungroupedValue) ||
            groups.any((g) => g.id == selectedGroupId)
        ? selectedGroupId
        : null;

    return DropdownButtonFormField<int?>(
      initialValue: validSelection,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.filterByGroup,
        prefixIcon: const Icon(Icons.filter_list),
      ),
      items: [
        DropdownMenuItem<int?>(
          value: null,
          child: Text(l10n.allGroups),
        ),
        ...groups.map(
          (g) => DropdownMenuItem<int?>(
            value: g.id,
            child: Text(g.name),
          ),
        ),
        if (includeUngrouped)
          DropdownMenuItem<int?>(
            value: ungroupedValue,
            child: Text(l10n.ungrouped),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
