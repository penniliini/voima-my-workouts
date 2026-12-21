// Dialog for editing or adding a single performed set (reps, weight in kg,
// and optional short comment) when modifying a completed workout from History.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class EditSetResult {
  const EditSetResult({
    required this.reps,
    required this.weightKg,
    required this.notes,
  });

  final int reps;
  final double weightKg;
  final String notes;
}

class EditSetDialog extends StatefulWidget {
  const EditSetDialog({
    super.key,
    this.initialReps,
    this.initialWeightKg,
    this.initialNotes = '',
  });

  final int? initialReps;
  final double? initialWeightKg;
  final String initialNotes;

  static Future<EditSetResult?> show(
    BuildContext context, {
    int? initialReps,
    double? initialWeightKg,
    String initialNotes = '',
  }) {
    return showDialog<EditSetResult>(
      context: context,
      builder: (_) => EditSetDialog(
        initialReps: initialReps,
        initialWeightKg: initialWeightKg,
        initialNotes: initialNotes,
      ),
    );
  }

  @override
  State<EditSetDialog> createState() => _EditSetDialogState();
}

class _EditSetDialogState extends State<EditSetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(
      text: widget.initialReps?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.initialWeightKg != null
          ? WorkoutFormatters.formatWeight(widget.initialWeightKg!)
          : '',
    );
    _notesController = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final reps = int.parse(_repsController.text.trim());
    final weightRaw = _weightController.text.trim().replaceAll(',', '.');
    final weightKg = weightRaw.isEmpty ? 0.0 : double.parse(weightRaw);
    Navigator.of(context).pop(
      EditSetResult(
        reps: reps,
        weightKg: weightKg,
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.editSetTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextFormField(
                controller: _repsController,
                autofocus: true,
                keyboardType: TextInputType.number,
                labelText: l10n.repsColumnLabel,
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null || parsed < 1) return l10n.invalidReps;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AppTextFormField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                labelText: l10n.weightColumnLabel,
                validator: (value) {
                  final trimmed = value?.trim().replaceAll(',', '.') ?? '';
                  if (trimmed.isEmpty) return null;
                  final parsed = double.tryParse(trimmed);
                  if (parsed == null || parsed < 0) return l10n.invalidWeight;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AppTextFormField(
                controller: _notesController,
                maxLines: 2,
                maxLength: WorkoutSet.maxNotesLength,
                labelText: l10n.setCommentTitle,
                hintText: l10n.setCommentHint,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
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
