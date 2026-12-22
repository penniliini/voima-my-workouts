// Focused card for the currently active exercise during a live workout.
// Shows up to 2 side-by-side recent history cards, planned rep range, and editable set rows.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_detail_screen.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_text_form_field.dart';
import 'package:voima/presentation/widgets/common/exercise_session_card.dart';

class ActiveExerciseCard extends StatelessWidget {
  const ActiveExerciseCard({
    super.key,
    required this.exerciseIndex,
    required this.block,
    required this.exercise,
    required this.onUpdateSet,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onMarkDone,
  });

  final int exerciseIndex;
  final ActiveExerciseBlock block;
  final Exercise? exercise;
  final void Function(
    int setIndex, {
    int? reps,
    double? weightKg,
    int? durationSeconds,
    double? distanceKm,
    bool isCardio,
    String? notes,
  }) onUpdateSet;
  final VoidCallback onAddSet;
  final void Function(int setIndex) onRemoveSet;
  final VoidCallback onMarkDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isCardio = exercise?.isCardio ?? false;
    final repRange = WorkoutFormatters.formatRepRange(
      block.targetRepsMin,
      block.targetRepsMax,
    );

    return AppCard.banner(
      context: context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise?.name ?? '#${block.exerciseId}',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 12,
                      children: [
                        if (exercise?.restSeconds != null)
                          Text(
                            l10n.restBadge(
                              WorkoutFormatters.formatRestDuration(
                                exercise!.restSeconds!,
                                minUnit: l10n.restMinUnit,
                                secUnit: l10n.restSecUnit,
                              ),
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        if (repRange != null)
                          Text(
                            l10n.targetPlanBadge(block.sets.length, repRange),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.viewHistoryTooltip,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExerciseDetailScreen(
                        exerciseId: block.exerciseId,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.history),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _RecentHistoryRow(history: block.recentHistory),
          const SizedBox(height: 16),
          Row(
            children: [
              const SizedBox(width: 32),
              if (isCardio) ...[
                Expanded(
                  child: Text(
                    l10n.durationMinColumnLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.durationSecColumnLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.distanceKmColumnLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ] else ...[
                Expanded(
                  child: Text(
                    l10n.repsColumnLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.weightColumnLabel,
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ],
              const SizedBox(width: 80),
            ],
          ),
          const SizedBox(height: 6),
          ...List.generate(block.sets.length, (setIndex) {
            final setDraft = block.sets[setIndex];
            return Padding(
              key: ValueKey('${block.instanceId}_set_$setIndex'),
              padding: const EdgeInsets.only(bottom: 8),
              child: _ActiveSetRow(
                setNumber: setIndex + 1,
                isCardio: isCardio,
                draft: setDraft,
                onChanged: ({
                  int? reps,
                  double? weightKg,
                  int? durationSeconds,
                  double? distanceKm,
                  bool isCardio = false,
                  String? notes,
                }) =>
                    onUpdateSet(
                  setIndex,
                  reps: reps,
                  weightKg: weightKg,
                  durationSeconds: durationSeconds,
                  distanceKm: distanceKm,
                  isCardio: isCardio,
                  notes: notes,
                ),
                onRemove: () => onRemoveSet(setIndex),
              ),
            );
          }),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.addSet,
                  icon: Icons.add,
                  isOutlined: true,
                  onPressed: onAddSet,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: l10n.markExerciseDone,
                  icon: Icons.check,
                  onPressed: onMarkDone,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentHistoryRow extends StatelessWidget {
  const _RecentHistoryRow({required this.history});

  final List<ExerciseSessionHistory> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (history.isEmpty) {
      return Text(
        l10n.previousSessionsEmpty,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    // Display chronologically left-to-right: older session on the left, latest on the right.
    final chronological = history.reversed.toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < chronological.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: ExerciseSessionCard(session: chronological[i]),
          ),
        ],
      ],
    );
  }
}

class _ActiveSetRow extends StatefulWidget {
  const _ActiveSetRow({
    required this.setNumber,
    required this.isCardio,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
  });

  final int setNumber;
  final bool isCardio;
  final ActiveSetDraft draft;
  final void Function({
    int? reps,
    double? weightKg,
    int? durationSeconds,
    double? distanceKm,
    bool isCardio,
    String? notes,
  }) onChanged;
  final VoidCallback onRemove;

  @override
  State<_ActiveSetRow> createState() => _ActiveSetRowState();
}

class _ActiveSetRowState extends State<_ActiveSetRow> {
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;
  late final TextEditingController _minController;
  late final TextEditingController _secController;
  late final TextEditingController _distanceController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(
      text: widget.draft.reps?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: widget.draft.weightKg != null
          ? WorkoutFormatters.formatWeight(widget.draft.weightKg!)
          : '',
    );
    if (widget.draft.durationSeconds != null &&
        widget.draft.durationSeconds! > 0) {
      final parts =
          WorkoutFormatters.splitRestSeconds(widget.draft.durationSeconds!);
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
      text: widget.draft.distanceKm != null
          ? WorkoutFormatters.formatDistance(widget.draft.distanceKm!)
          : '',
    );
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    _minController.dispose();
    _secController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  void _emitChange() {
    if (widget.isCardio) {
      final mins = int.tryParse(_minController.text.trim());
      final secs = int.tryParse(_secController.text.trim());
      final totalSec = WorkoutFormatters.toTotalRestSeconds(
        minutes: mins,
        seconds: secs,
      );
      final distRaw = _distanceController.text.trim().replaceAll(',', '.');
      final dist = distRaw.isEmpty ? null : double.tryParse(distRaw);
      widget.onChanged(
        durationSeconds: totalSec,
        distanceKm: dist,
        isCardio: true,
      );
      return;
    }

    final reps = int.tryParse(_repsController.text.trim());
    final weightNormalized =
        _weightController.text.trim().replaceAll(',', '.');
    final weight = double.tryParse(weightNormalized);
    widget.onChanged(reps: reps, weightKg: weight);
  }

  Future<void> _editComment() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _SetCommentDialog(initialComment: widget.draft.notes),
    );
    if (result != null && mounted) {
      widget.onChanged(notes: result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasComment = widget.draft.notes.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '#${widget.setNumber}',
                style: theme.textTheme.labelLarge,
              ),
            ),
            if (widget.isCardio) ...[
              Expanded(
                child: TextFormField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  onChanged: (_) => _emitChange(),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: _secController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  onChanged: (_) => _emitChange(),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: TextFormField(
                  controller: _distanceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  onChanged: (_) => _emitChange(),
                ),
              ),
            ] else ...[
              Expanded(
                child: TextFormField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  onChanged: (_) => _emitChange(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _weightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                  onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  onChanged: (_) => _emitChange(),
                ),
              ),
            ],
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: l10n.setCommentTooltip,
              onPressed: _editComment,
              icon: Icon(
                hasComment ? Icons.chat_bubble : Icons.chat_bubble_outline,
                size: 18,
                color: hasComment ? theme.colorScheme.primary : null,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: widget.onRemove,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        if (hasComment)
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 4),
            child: Text(
              widget.draft.notes,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}

class _SetCommentDialog extends StatefulWidget {
  const _SetCommentDialog({required this.initialComment});

  final String initialComment;

  @override
  State<_SetCommentDialog> createState() => _SetCommentDialogState();
}

class _SetCommentDialogState extends State<_SetCommentDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialComment);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.setCommentTitle),
      content: AppTextFormField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        maxLength: WorkoutSet.maxNotesLength,
        labelText: l10n.setCommentTitle,
        hintText: l10n.setCommentHint,
        onFieldSubmitted: (_) => _submit(),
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
