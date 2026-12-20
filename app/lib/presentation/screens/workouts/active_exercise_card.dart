// Focused card for the currently active exercise during a live workout.
// Shows up to 2 side-by-side recent history cards, planned rep range, and editable set rows.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_detail_screen.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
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
  final void Function(int setIndex, {int? reps, double? weightKg}) onUpdateSet;
  final VoidCallback onAddSet;
  final void Function(int setIndex) onRemoveSet;
  final VoidCallback onMarkDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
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
              const SizedBox(width: 40),
            ],
          ),
          const SizedBox(height: 6),
          ...List.generate(block.sets.length, (setIndex) {
            final setDraft = block.sets[setIndex];
            return Padding(
              key: ValueKey('${block.exerciseId}_set_$setIndex'),
              padding: const EdgeInsets.only(bottom: 8),
              child: _ActiveSetRow(
                setNumber: setIndex + 1,
                draft: setDraft,
                onChanged: ({int? reps, double? weightKg}) =>
                    onUpdateSet(setIndex, reps: reps, weightKg: weightKg),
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
    required this.draft,
    required this.onChanged,
    required this.onRemove,
  });

  final int setNumber;
  final ActiveSetDraft draft;
  final void Function({int? reps, double? weightKg}) onChanged;
  final VoidCallback onRemove;

  @override
  State<_ActiveSetRow> createState() => _ActiveSetRowState();
}

class _ActiveSetRowState extends State<_ActiveSetRow> {
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;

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
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _emitChange() {
    final reps = int.tryParse(_repsController.text.trim());
    final weightNormalized =
        _weightController.text.trim().replaceAll(',', '.');
    final weight = double.tryParse(weightNormalized);
    widget.onChanged(reps: reps, weightKg: weight);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            '#${widget.setNumber}',
            style: theme.textTheme.labelLarge,
          ),
        ),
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
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            scrollPadding: const EdgeInsets.only(bottom: 140),
            onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
            onChanged: (_) => _emitChange(),
          ),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: widget.onRemove,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
