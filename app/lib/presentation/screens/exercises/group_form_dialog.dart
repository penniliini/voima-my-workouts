// Dialog for creating or renaming a user-defined exercise group
// with case-insensitive duplicate validation.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class GroupFormDialog extends StatefulWidget {
  const GroupFormDialog({
    super.key,
    this.existingGroup,
  });

  final ExerciseGroup? existingGroup;

  /// Opens the dialog and returns the created/updated group, or null if cancelled.
  static Future<ExerciseGroup?> show(
    BuildContext context, {
    ExerciseGroup? existingGroup,
  }) {
    return showDialog<ExerciseGroup>(
      context: context,
      builder: (_) => GroupFormDialog(existingGroup: existingGroup),
    );
  }

  @override
  State<GroupFormDialog> createState() => _GroupFormDialogState();
}

class _GroupFormDialogState extends State<GroupFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingGroup?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ExerciseProvider>();
    final name = _nameController.text.trim();

    if (widget.existingGroup == null) {
      final created = await provider.createGroup(name);
      if (mounted) Navigator.of(context).pop(created);
    } else {
      await provider.renameGroup(widget.existingGroup!, name);
      if (mounted) {
        Navigator.of(context).pop(widget.existingGroup!.copyWith(name: name));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ExerciseProvider>();
    final isEditing = widget.existingGroup != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.editGroup : l10n.addGroup),
      content: Form(
        key: _formKey,
        child: AppTextFormField(
          controller: _nameController,
          autofocus: true,
          labelText: l10n.groupNameLabel,
          hintText: l10n.groupNameHint,
          validator: (value) {
            final trimmed = value?.trim() ?? '';
            if (trimmed.isEmpty) return l10n.groupNameRequired;
            if (provider.hasGroupWithName(
              trimmed,
              excludeId: widget.existingGroup?.id,
            )) {
              return l10n.groupAlreadyExists;
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
