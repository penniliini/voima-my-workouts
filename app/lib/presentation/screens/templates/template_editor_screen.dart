// Screen for creating or editing a workout template (name, notes, target sets)
// and reordering its exercises via drag-and-drop.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/templates/exercise_picker_sheet.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';

class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({
    super.key,
    this.existingTemplate,
    this.initialExercises = const [],
  });

  final WorkoutTemplate? existingTemplate;
  final List<TemplateExercise> initialExercises;

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _DraftExercise {
  _DraftExercise({
    required this.instanceId,
    required this.exerciseId,
    required this.targetSets,
    int? targetRepsMin,
    int? targetRepsMax,
  })  : minRepsController = TextEditingController(
          text: targetRepsMin?.toString() ?? '',
        ),
        maxRepsController = TextEditingController(
          text: targetRepsMax?.toString() ?? '',
        );

  final int instanceId;
  final int exerciseId;
  int targetSets;
  final TextEditingController minRepsController;
  final TextEditingController maxRepsController;

  int? get targetRepsMin => int.tryParse(minRepsController.text.trim());
  int? get targetRepsMax => int.tryParse(maxRepsController.text.trim());

  void dispose() {
    minRepsController.dispose();
    maxRepsController.dispose();
  }
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  static const int _defaultTargetSets = 3;
  static const int _minTargetSets = 1;
  static const int _maxTargetSets = 20;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _notesController;
  late final List<_DraftExercise> _items;
  int _nextInstanceId = 0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingTemplate?.name ?? '',
    );
    _notesController = TextEditingController(
      text: widget.existingTemplate?.notes ?? '',
    );
    _items = widget.initialExercises
        .map(
          (e) => _DraftExercise(
            instanceId: _nextInstanceId++,
            exerciseId: e.exerciseId,
            targetSets: e.targetSets,
            targetRepsMin: e.targetRepsMin,
            targetRepsMax: e.targetRepsMax,
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _pickExercises() async {
    final counts = <int, int>{};
    for (final item in _items) {
      counts[item.exerciseId] = (counts[item.exerciseId] ?? 0) + 1;
    }
    final picked = await ExercisePickerSheet.show(
      context,
      existingCounts: counts,
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    setState(() {
      for (final exerciseId in picked) {
        _items.add(
          _DraftExercise(
            instanceId: _nextInstanceId++,
            exerciseId: exerciseId,
            targetSets: _defaultTargetSets,
          ),
        );
      }
    });
  }

  void _reorderItem(int oldIndex, int newIndex) {
    setState(() {
      final moved = _items.removeAt(oldIndex);
      _items.insert(newIndex, moved);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final workoutProvider = context.read<WorkoutProvider>();
    final exercises = [
      for (var i = 0; i < _items.length; i++)
        TemplateExercise(
          templateId: widget.existingTemplate?.id ?? 0,
          exerciseId: _items[i].exerciseId,
          sortOrder: i,
          targetSets: _items[i].targetSets,
          targetRepsMin: _items[i].targetRepsMin,
          targetRepsMax: _items[i].targetRepsMax,
        ),
    ];

    await workoutProvider.saveTemplate(
      existing: widget.existingTemplate,
      name: _nameController.text.trim(),
      notes: _notesController.text.trim(),
      exercises: exercises,
    );

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existingTemplate;
    if (existing == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.deleteProgram,
      message: l10n.deleteProgramConfirm(existing.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await context.read<WorkoutProvider>().deleteTemplate(existing.id!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final exerciseProvider = context.watch<ExerciseProvider>();
    final isEditing = widget.existingTemplate != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editProgram : l10n.addProgram),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: l10n.delete,
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextFormField(
                    controller: _nameController,
                    autofocus: !isEditing,
                    labelText: l10n.programNameLabel,
                    hintText: l10n.programNameHint,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.programNameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  AppTextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    labelText: l10n.notesLabel,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.programExercisesLabel,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _pickExercises,
                        icon: const Icon(Icons.add),
                        label: Text(l10n.pickExercises),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          l10n.programExercisesEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _items.length,
                      onReorderItem: _reorderItem,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        final exercise =
                            exerciseProvider.exerciseById(item.exerciseId);
                        return AppCard(
                          key: ValueKey(item.instanceId),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  ReorderableDragStartListener(
                                    index: index,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.drag_handle,
                                        semanticLabel: l10n.dragToReorderHint,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      exercise?.name ?? '#${item.exerciseId}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: item.targetSets > _minTargetSets
                                        ? () =>
                                            setState(() => item.targetSets--)
                                        : null,
                                    icon:
                                        const Icon(Icons.remove_circle_outline),
                                  ),
                                  Text(
                                    l10n.targetSetsShort(item.targetSets),
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: item.targetSets < _maxTargetSets
                                        ? () =>
                                            setState(() => item.targetSets++)
                                        : null,
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      setState(() {
                                        final removed = _items.removeAt(index);
                                        removed.dispose();
                                      });
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Row(
                                  children: [
                                    Text(
                                      l10n.targetRepsLabel,
                                      style: theme.textTheme.labelMedium,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: AppTextFormField(
                                        controller: item.minRepsController,
                                        keyboardType: TextInputType.number,
                                        labelText: l10n.targetRepsMinHint,
                                      ),
                                    ),
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8),
                                      child: Text('–'),
                                    ),
                                    Expanded(
                                      child: AppTextFormField(
                                        controller: item.maxRepsController,
                                        keyboardType: TextInputType.number,
                                        labelText: l10n.targetRepsMaxHint,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  label: l10n.save,
                  onPressed: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
