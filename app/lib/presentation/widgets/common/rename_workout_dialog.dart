// Reusable dialog for renaming an active or completed workout session.
// Validates non-empty input and owns its TextEditingController lifecycle safely.

import 'package:material_ui/material_ui.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class RenameWorkoutDialog extends StatefulWidget {
  const RenameWorkoutDialog({
    super.key,
    required this.initialName,
    this.title,
  });

  final String initialName;
  final String? title;

  static Future<String?> show(
    BuildContext context, {
    required String initialName,
    String? title,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => RenameWorkoutDialog(
        initialName: initialName,
        title: title,
      ),
    );
  }

  @override
  State<RenameWorkoutDialog> createState() => _RenameWorkoutDialogState();
}

class _RenameWorkoutDialogState extends State<RenameWorkoutDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(widget.title ?? l10n.renameWorkoutTitle),
      content: Form(
        key: _formKey,
        child: AppTextFormField(
          controller: _controller,
          autofocus: true,
          labelText: l10n.workoutNameLabel,
          onFieldSubmitted: (_) => _submit(),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return l10n.workoutNameRequired;
            }
            return null;
          },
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
