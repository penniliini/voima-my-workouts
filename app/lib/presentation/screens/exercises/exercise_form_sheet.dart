import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/group_form_dialog.dart';
import 'package:voima/presentation/state/exercise_provider.dart';

/// Modal bottom sheet for creating or editing an [Exercise].
class ExerciseFormSheet extends StatefulWidget {
  const ExerciseFormSheet({
    super.key,
    this.existingExercise,
    this.initialGroupId,
  });

  final Exercise? existingExercise;
  final int? initialGroupId;

  static Future<void> show(
    BuildContext context, {
    Exercise? existingExercise,
    int? initialGroupId,
  }) {
    return showModalBottomSheet<void>(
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
  late final TextEditingController _restController;
  late final TextEditingController _notesController;
  int? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExercise;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _restController = TextEditingController(
      text: existing?.restSeconds?.toString() ?? '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedGroupId = existing != null
        ? existing.groupId
        : (widget.initialGroupId != null && widget.initialGroupId! > 0
            ? widget.initialGroupId
            : null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _restController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addNewGroupInline() async {
    final created = await GroupFormDialog.show(context);
    if (created != null && mounted) {
      setState(() => _selectedGroupId = created.id);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ExerciseProvider>();
    final name = _nameController.text.trim();
    final restText = _restController.text.trim();
    final restSeconds = restText.isEmpty ? null : int.parse(restText);
    final notes = _notesController.text.trim();

    if (widget.existingExercise == null) {
      await provider.createExercise(
        name: name,
        groupId: _selectedGroupId,
        restSeconds: restSeconds,
        notes: notes,
      );
    } else {
      await provider.updateExercise(
        widget.existingExercise!.copyWith(
          name: name,
          groupId: _selectedGroupId,
          clearGroupId: _selectedGroupId == null,
          restSeconds: restSeconds,
          clearRestSeconds: restSeconds == null,
          notes: notes,
        ),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.exerciseNameLabel,
                  hintText: l10n.exerciseNameHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.exerciseNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      initialValue: groups.any((g) => g.id == _selectedGroupId)
                          ? _selectedGroupId
                          : null,
                      decoration: InputDecoration(
                        labelText: l10n.exerciseGroupLabel,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(l10n.noGroupOption),
                        ),
                        ...groups.map(
                          (g) => DropdownMenuItem<int?>(
                            value: g.id,
                            child: Text(g.name),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedGroupId = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: l10n.addGroup,
                    onPressed: _addNewGroupInline,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _restController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.restSecondsLabel,
                  hintText: l10n.restSecondsHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) return null;
                  final parsed = int.tryParse(trimmed);
                  if (parsed == null || parsed < 0) {
                    return l10n.restSecondsInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.notesLabel,
                  hintText: l10n.notesHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _submit,
                    child: Text(l10n.save),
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
