// Dialog for editing or adding a single performed set (strength or cardio/time)
// with optional short comment when modifying a completed workout from History.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';

class EditSetResult {
  const EditSetResult({
    required this.reps,
    required this.weightKg,
    this.durationSeconds,
    this.distanceKm,
    required this.notes,
  });

  final int reps;
  final double weightKg;
  final int? durationSeconds;
  final double? distanceKm;
  final String notes;
}

class EditSetDialog extends StatefulWidget {
  const EditSetDialog({
    super.key,
    this.isCardio = false,
    this.initialReps,
    this.initialWeightKg,
    this.initialDurationSeconds,
    this.initialDistanceKm,
    this.initialNotes = '',
  });

  final bool isCardio;
  final int? initialReps;
  final double? initialWeightKg;
  final int? initialDurationSeconds;
  final double? initialDistanceKm;
  final String initialNotes;

  static Future<EditSetResult?> show(
    BuildContext context, {
    bool isCardio = false,
    int? initialReps,
    double? initialWeightKg,
    int? initialDurationSeconds,
    double? initialDistanceKm,
    String initialNotes = '',
  }) {
    return showDialog<EditSetResult>(
      context: context,
      builder: (_) => EditSetDialog(
        isCardio: isCardio,
        initialReps: initialReps,
        initialWeightKg: initialWeightKg,
        initialDurationSeconds: initialDurationSeconds,
        initialDistanceKm: initialDistanceKm,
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
  late final TextEditingController _minController;
  late final TextEditingController _secController;
  late final TextEditingController _distanceController;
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
    if (widget.initialDurationSeconds != null &&
        widget.initialDurationSeconds! > 0) {
      final parts =
          WorkoutFormatters.splitRestSeconds(widget.initialDurationSeconds!);
      _minController = TextEditingController(
        text: parts.minutes > 0 ? parts.minutes.toString() : '',
      );
      _secController = TextEditingController(
        text: parts.seconds > 0 ? parts.seconds.toString() : '',
      );
    } else {
      _minController = TextEditingController();
      _secController = TextEditingController();
    }
    _distanceController = TextEditingController(
      text: widget.initialDistanceKm != null
          ? WorkoutFormatters.formatDistance(widget.initialDistanceKm!)
          : '',
    );
    _notesController = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    _minController.dispose();
    _secController.dispose();
    _distanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.isCardio) {
      final mins = int.tryParse(_minController.text.trim());
      final secs = int.tryParse(_secController.text.trim());
      final totalSec = WorkoutFormatters.toTotalRestSeconds(
        minutes: mins,
        seconds: secs,
      );
      final distRaw = _distanceController.text.trim().replaceAll(',', '.');
      final distKm = distRaw.isEmpty ? null : double.parse(distRaw);
      Navigator.of(context).pop(
        EditSetResult(
          reps: 0,
          weightKg: 0,
          durationSeconds: totalSec,
          distanceKm: distKm,
          notes: _notesController.text.trim(),
        ),
      );
      return;
    }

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
              if (widget.isCardio) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextFormField(
                        controller: _minController,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        labelText: l10n.durationMinColumnLabel,
                        validator: (value) {
                          final minText = value?.trim() ?? '';
                          final secText = _secController.text.trim();
                          final mins =
                              minText.isEmpty ? null : int.tryParse(minText);
                          final secs =
                              secText.isEmpty ? null : int.tryParse(secText);
                          if (minText.isNotEmpty &&
                              (mins == null || mins < 0)) {
                            return l10n.invalidDuration;
                          }
                          final total = WorkoutFormatters.toTotalRestSeconds(
                            minutes: mins,
                            seconds: secs,
                          );
                          if (total == null || total <= 0) {
                            return l10n.invalidDuration;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppTextFormField(
                        controller: _secController,
                        keyboardType: TextInputType.number,
                        labelText: l10n.durationSecColumnLabel,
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
                const SizedBox(height: 12),
                AppTextFormField(
                  controller: _distanceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  labelText: l10n.distanceKmColumnLabel,
                  validator: (value) {
                    final trimmed = value?.trim().replaceAll(',', '.') ?? '';
                    if (trimmed.isEmpty) return null;
                    final parsed = double.tryParse(trimmed);
                    if (parsed == null || parsed < 0) {
                      return l10n.invalidDistance;
                    }
                    return null;
                  },
                ),
              ] else ...[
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
              ],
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
