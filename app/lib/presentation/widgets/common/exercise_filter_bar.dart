// Reusable search + group dropdown filter bar for exercise lists.
// Shared between ExercisesScreen and ExercisePickerSheet to avoid duplicated filter UI.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';
import 'package:voima/presentation/widgets/common/group_filter_dropdown.dart';

class ExerciseFilterBar extends StatelessWidget {
  const ExerciseFilterBar({
    super.key,
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.groups,
    required this.selectedGroupId,
    required this.onGroupChanged,
    this.ungroupedValue = -1,
    this.includeUngrouped = true,
  });

  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final List<ExerciseGroup> groups;
  final int? selectedGroupId;
  final ValueChanged<int?> onGroupChanged;
  final int ungroupedValue;
  final bool includeUngrouped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextFormField(
          controller: searchController,
          labelText: l10n.searchExercisesHint,
          prefixIcon: Icons.search,
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    onQueryChanged('');
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          onChanged: onQueryChanged,
        ),
        if (groups.isNotEmpty) ...[
          const SizedBox(height: 8),
          GroupFilterDropdown(
            groups: groups,
            selectedGroupId: selectedGroupId,
            ungroupedValue: ungroupedValue,
            includeUngrouped: includeUngrouped,
            onChanged: onGroupChanged,
          ),
        ],
      ],
    );
  }
}
