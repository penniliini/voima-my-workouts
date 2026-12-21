// Live gym workout screen implementing the 3-state focus layout:
// collapsed completed exercises, expanded active exercise, and compact switchable upcoming exercises.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/templates/exercise_picker_sheet.dart';
import 'package:voima/presentation/screens/workouts/active_exercise_card.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';

class ActiveWorkoutScreen extends StatelessWidget {
  const ActiveWorkoutScreen({super.key});

  Future<void> _editStartTime(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ActiveWorkoutProvider>();
    final current = provider.session?.startedAt?.toLocal() ?? DateTime.now();
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null || !context.mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final ok = await provider.updateStartedAt(combined);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.startTimeCannotBeFuture)),
      );
    }
  }

  Future<void> _addExercise(BuildContext context) async {
    final activeProvider = context.read<ActiveWorkoutProvider>();
    final existingIds =
        activeProvider.exercises.map((e) => e.exerciseId).toSet();
    final picked = await ExercisePickerSheet.show(
      context,
      alreadySelectedIds: existingIds,
    );
    if (picked != null && picked.isNotEmpty && context.mounted) {
      await activeProvider.addExercises(picked);
    }
  }

  Future<void> _finishWorkout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.finishWorkout,
      message: l10n.finishWorkoutConfirm,
      confirmLabel: l10n.finishWorkout,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed || !context.mounted) return;

    final summary = await context.read<ActiveWorkoutProvider>().finishWorkout();
    if (summary == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.workoutSummaryTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summary.sessionName,
              style: Theme.of(dialogContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.workoutDurationMinutes(summary.durationMinutes)),
            const SizedBox(height: 4),
            Text(l10n.workoutSetsCompleted(summary.loggedSetCount)),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.done),
          ),
        ],
      ),
    );

    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _discardWorkout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.discardWorkout,
      message: l10n.discardWorkoutConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<ActiveWorkoutProvider>().discardWorkout();
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final activeProvider = context.watch<ActiveWorkoutProvider>();
    final exerciseProvider = context.watch<ExerciseProvider>();
    final session = activeProvider.session;

    if (session == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final startedLabel = session.startedAt != null
        ? l10n.startedAtShort(WorkoutFormatters.formatTime(session.startedAt!))
        : '';

    final allBlocks = activeProvider.exercises;
    final activeIdx = activeProvider.activeExerciseIndex;

    final completedIndices = <int>[];
    final upcomingIndices = <int>[];
    for (var i = 0; i < allBlocks.length; i++) {
      if (i == activeIdx) continue;
      if (allBlocks[i].isCompleted) {
        completedIndices.add(i);
      } else {
        upcomingIndices.add(i);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.name),
            if (startedLabel.isNotEmpty)
              GestureDetector(
                onTap: () => _editStartTime(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      startedLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.editStartTime,
            onPressed: () => _editStartTime(context),
            icon: const Icon(Icons.schedule),
          ),
          IconButton(
            tooltip: l10n.discardWorkout,
            onPressed: () => _discardWorkout(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: allBlocks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.activeWorkoutEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (completedIndices.isNotEmpty) ...[
                  Text(
                    l10n.completedExercisesTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...completedIndices.map((idx) {
                    final ex = exerciseProvider
                        .exerciseById(allBlocks[idx].exerciseId);
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      onTap: () => activeProvider.selectExercise(idx),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ex?.name ?? '#${allBlocks[idx].exerciseId}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                if (activeIdx != null) ...[
                  ActiveExerciseCard(
                    key: ValueKey('active_${allBlocks[activeIdx].exerciseId}'),
                    exerciseIndex: activeIdx,
                    block: allBlocks[activeIdx],
                    exercise: exerciseProvider
                        .exerciseById(allBlocks[activeIdx].exerciseId),
                    onUpdateSet: (setIdx, {reps, weightKg, notes}) {
                      activeProvider.updateSet(
                        activeIdx,
                        setIdx,
                        reps: reps,
                        weightKg: weightKg,
                        notes: notes,
                      );
                    },
                    onAddSet: () => activeProvider.addSet(activeIdx),
                    onRemoveSet: (setIdx) =>
                        activeProvider.removeSet(activeIdx, setIdx),
                    onMarkDone: activeProvider.markCurrentExerciseDone,
                  ),
                  const SizedBox(height: 16),
                ],
                if (upcomingIndices.isNotEmpty) ...[
                  Text(
                    l10n.upcomingExercisesTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...upcomingIndices.map((idx) {
                    final block = allBlocks[idx];
                    final ex = exerciseProvider.exerciseById(block.exerciseId);
                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      onTap: () => activeProvider.selectExercise(idx),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ex?.name ?? '#${block.exerciseId}',
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            l10n.targetSetsShort(block.targetSets),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right, size: 18),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.addExerciseToWorkout,
                  icon: Icons.add,
                  isOutlined: true,
                  onPressed: () => _addExercise(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: l10n.finishWorkout,
                  icon: Icons.flag_outlined,
                  onPressed: () => _finishWorkout(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
