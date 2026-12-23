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
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/state/workout_timer_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';
import 'package:voima/presentation/widgets/common/location_input.dart';
import 'package:voima/presentation/widgets/common/rename_workout_dialog.dart';
import 'package:voima/presentation/widgets/common/workout_timer_sheet.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  int _lastSeenCompletedEvents = 0;

  @override
  void initState() {
    super.initState();
    _lastSeenCompletedEvents =
        context.read<WorkoutTimerProvider>().completedEvents;
    _setWakelock(true);
  }

  @override
  void dispose() {
    _setWakelock(false);
    super.dispose();
  }

  Future<void> _setWakelock(bool enabled) async {
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Ignore platform channel errors in headless test environments.
    }
  }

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

  Future<void> _editLocation(BuildContext context) async {
    final activeProvider = context.read<ActiveWorkoutProvider>();
    final workoutProvider = context.read<WorkoutProvider>();
    final current = activeProvider.session?.location ?? '';
    final picked = await LocationPickerDialog.show(
      context,
      initialLocation: current,
      suggestions: workoutProvider.locations,
    );
    if (picked == null || !context.mounted) return;
    await activeProvider.updateLocation(picked);
    await workoutProvider.loadAll();
  }

  Future<void> _editName(BuildContext context) async {
    final activeProvider = context.read<ActiveWorkoutProvider>();
    final current = activeProvider.session?.name ?? '';
    final renamed = await RenameWorkoutDialog.show(
      context,
      initialName: current,
    );
    if (renamed == null || !context.mounted) return;
    await activeProvider.updateName(renamed);
  }

  Future<void> _addExercise(BuildContext context) async {
    final activeProvider = context.read<ActiveWorkoutProvider>();
    final counts = <int, int>{};
    for (final block in activeProvider.exercises) {
      counts[block.exerciseId] = (counts[block.exerciseId] ?? 0) + 1;
    }
    final picked = await ExercisePickerSheet.show(
      context,
      existingCounts: counts,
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

    context.read<WorkoutTimerProvider>().stop();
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
    context.read<WorkoutTimerProvider>().stop();
    await context.read<ActiveWorkoutProvider>().discardWorkout();
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final activeProvider = context.watch<ActiveWorkoutProvider>();
    final exerciseProvider = context.watch<ExerciseProvider>();
    final timerProvider = context.watch<WorkoutTimerProvider>();
    final session = activeProvider.session;

    if (timerProvider.completedEvents > _lastSeenCompletedEvents) {
      _lastSeenCompletedEvents = timerProvider.completedEvents;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.timerDoneMessage),
            action: SnackBarAction(
              label: l10n.timerRestart,
              onPressed: () => context.read<WorkoutTimerProvider>().restart(),
            ),
          ),
        );
      });
    }

    if (session == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final currentExBlock = activeProvider.currentExercise;
    final suggestedRestSeconds = currentExBlock != null
        ? exerciseProvider.exerciseById(currentExBlock.exerciseId)?.restSeconds
        : null;

    final startedTimeText = session.startedAt != null
        ? WorkoutFormatters.formatTime(session.startedAt!)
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
        title: GestureDetector(
          onTap: () => _editName(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  session.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.edit_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (timerProvider.isActive)
                          ActionChip(
                            avatar: Icon(
                              timerProvider.isRunning
                                  ? Icons.timer
                                  : Icons.pause,
                              size: 16,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                            backgroundColor: theme.colorScheme.primaryContainer,
                            label: Text(
                              WorkoutFormatters.formatClockDuration(
                                timerProvider.remainingSeconds,
                              ),
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            onPressed: () => WorkoutTimerSheet.show(
                              context,
                              suggestedSeconds: suggestedRestSeconds,
                            ),
                          )
                        else
                          ActionChip(
                            avatar: const Icon(Icons.timer_outlined, size: 16),
                            label: Text(l10n.timerTitle),
                            onPressed: () => WorkoutTimerSheet.show(
                              context,
                              suggestedSeconds: suggestedRestSeconds,
                            ),
                          ),
                        const SizedBox(width: 6),
                        ActionChip(
                          avatar: const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                          ),
                          label: Text(
                            session.location.isNotEmpty
                                ? session.location
                                : l10n.noLocationSet,
                          ),
                          onPressed: () => _editLocation(context),
                        ),
                        if (startedTimeText.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          ActionChip(
                            avatar: const Icon(Icons.schedule, size: 16),
                            label: Text(startedTimeText),
                            onPressed: () => _editStartTime(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.discardWorkout,
                  onPressed: () => _discardWorkout(context),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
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
                    key: ValueKey('active_${allBlocks[activeIdx].instanceId}'),
                    exerciseIndex: activeIdx,
                    block: allBlocks[activeIdx],
                    exercise: exerciseProvider
                        .exerciseById(allBlocks[activeIdx].exerciseId),
                    onUpdateSet: (
                      setIdx, {
                      reps,
                      weightKg,
                      durationSeconds,
                      distanceKm,
                      isCardio = false,
                      notes,
                    }) {
                      activeProvider.updateSet(
                        activeIdx,
                        setIdx,
                        reps: reps,
                        weightKg: weightKg,
                        durationSeconds: durationSeconds,
                        distanceKm: distanceKm,
                        isCardio: isCardio,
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
