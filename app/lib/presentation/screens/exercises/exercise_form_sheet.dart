// Modal form sheet for creating or editing an exercise.
// Handles multi-group assignment, inline group creation, rest time, and notes.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/group_form_dialog.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';

class ExerciseFormSheet extends StatefulWidget {
  const ExerciseFormSheet({
    super.key,
    this.existingExercise,
    this.initialGroupId,
  });

  final Exercise? existingExercise;
  final int? initialGroupId;

  static Future<Exercise?> show(
    BuildContext context, {
    Exercise? existingExercise,
    int? initialGroupId,
  }) {
    return showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ExerciseFormSheet(
        existingExercise: existingExercise,
        initialGroupId: initialGroupId,
      ),
    );
  }

  @override
  State<ExerciseFormSheet> createState() => _ExerciseFormSheetState();
}

class _ExerciseFormSheetState extends State<ExerciseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _restMinutesController;
  late final TextEditingController _restSecondsController;
  late final TextEditingController _notesController;
  late final Set<int> _selectedGroupIds;
  late ExerciseMetricType _metricType;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExercise;
    _metricType = existing?.metricType ?? ExerciseMetricType.strength;
    _nameController = TextEditingController(text: existing?.name ?? '');
    if (existing?.restSeconds != null) {
      final parts = WorkoutFormatters.splitRestSeconds(existing!.restSeconds!);
      _restMinutesController = TextEditingController(
        text: parts.minutes > 0 ? parts.minutes.toString() : '',
      );
      _restSecondsController = TextEditingController(
        text: parts.seconds > 0 ? parts.seconds.toString() : '',
      );
    } else {
      _restMinutesController = TextEditingController();
      _restSecondsController = TextEditingController();
    }
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedGroupIds = existing != null
        ? existing.groupIds.toSet()
        : (widget.initialGroupId != null && widget.initialGroupId! > 0
            ? {widget.initialGroupId!}
            : <int>{});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _restMinutesController.dispose();
    _restSecondsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addNewGroupInline() async {
    final created = await GroupFormDialog.show(context);
    if (created?.id != null && mounted) {
      setState(() => _selectedGroupIds.add(created!.id!));
    }
  }

  Future<void> _manageGroup(ExerciseGroup group) async {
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

    if (!mounted) return;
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
      if (confirmed && mounted) {
        _selectedGroupIds.remove(group.id);
        await context.read<ExerciseProvider>().deleteGroup(group.id!);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ExerciseProvider>();
    final name = _nameController.text.trim();
    final minText = _restMinutesController.text.trim();
    final secText = _restSecondsController.text.trim();
    final restSeconds = WorkoutFormatters.toTotalRestSeconds(
      minutes: minText.isEmpty ? null : int.parse(minText),
      seconds: secText.isEmpty ? null : int.parse(secText),
    );
    final notes = _notesController.text.trim();
    final validGroupIds = _selectedGroupIds
        .where((id) => provider.groups.any((g) => g.id == id))
        .toList();

    Exercise saved;
    if (widget.existingExercise == null) {
      saved = await provider.createExercise(
        name: name,
        groupIds: validGroupIds,
        metricType: _metricType,
        restSeconds: restSeconds,
        notes: notes,
      );
    } else {
      saved = widget.existingExercise!.copyWith(
        name: name,
        groupIds: validGroupIds,
        metricType: _metricType,
        restSeconds: restSeconds,
        clearRestSeconds: restSeconds == null,
        notes: notes,
      );
      await provider.updateExercise(saved);
    }

    if (mounted) Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final groups = context.watch<ExerciseProvider>().groups;
    final isEditing = widget.existingExercise != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? l10n.editExercise : l10n.addExercise,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              AppTextFormField(
                controller: _nameController,
                autofocus: !isEditing,
                labelText: l10n.exerciseNameLabel,
                hintText: l10n.exerciseNameHint,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.exerciseNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.metricTypeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<ExerciseMetricType>(
                segments: [
                  ButtonSegment<ExerciseMetricType>(
                    value: ExerciseMetricType.strength,
                    label: Text(l10n.metricStrength),
                    icon: const Icon(Icons.fitness_center, size: 18),
                  ),
                  ButtonSegment<ExerciseMetricType>(
                    value: ExerciseMetricType.cardio,
                    label: Text(l10n.metricCardio),
                    icon: const Icon(Icons.directions_run, size: 18),
                  ),
                ],
                selected: {_metricType},
                onSelectionChanged: (selection) {
                  setState(() => _metricType = selection.first);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.exerciseGroupsLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addNewGroupInline,
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l10n.addGroup),
                  ),
                ],
              ),
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.noGroupsCreatedYet,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: groups.map((group) {
                    final isSelected = _selectedGroupIds.contains(group.id);
                    return GestureDetector(
                      onLongPress: () => _manageGroup(group),
                      child: FilterChip(
                        label: Text(group.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedGroupIds.add(group.id!);
                            } else {
                              _selectedGroupIds.remove(group.id);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 16),
              Text(
                l10n.restTimeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextFormField(
                      controller: _restMinutesController,
                      keyboardType: TextInputType.number,
                      labelText: l10n.restMinutesLabel,
                      hintText: '1',
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) return null;
                        final parsed = int.tryParse(trimmed);
                        if (parsed == null || parsed < 0) {
                          return l10n.restMinutesInvalid;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextFormField(
                      controller: _restSecondsController,
                      keyboardType: TextInputType.number,
                      labelText: l10n.restSecondsShortLabel,
                      hintText: '30',
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) return null;
                        final parsed = int.tryParse(trimmed);
                        if (parsed == null || parsed < 0 || parsed > 59) {
                          return l10n.restSecondsRangeInvalid;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextFormField(
                controller: _notesController,
                maxLines: 3,
                labelText: l10n.notesLabel,
                hintText: l10n.notesHint,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.cancel,
                      isOutlined: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: l10n.save,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
