// Detail view for a completed workout session from History.
// Starts read-only and requires confirmation before editing past timestamps or sets.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/exercises/exercise_detail_screen.dart';
import 'package:voima/presentation/screens/history/edit_set_dialog.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_page_container.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';
import 'package:voima/presentation/widgets/common/location_input.dart';
import 'package:voima/presentation/widgets/common/rename_workout_dialog.dart';

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({
    super.key,
    required this.sessionId,
  });

  final int sessionId;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  bool _isEditing = false;
  List<WorkoutSet> _sets = const [];
  bool _loadingSets = true;

  @override
  void initState() {
    super.initState();
    _loadSets();
  }

  Future<void> _loadSets() async {
    final sets = await context
        .read<WorkoutProvider>()
        .getSetsForSession(widget.sessionId);
    if (!mounted) return;
    setState(() {
      _sets = sets;
      _loadingSets = false;
    });
  }

  Future<void> _toggleEditMode() async {
    if (_isEditing) {
      setState(() => _isEditing = false);
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.editPastWorkoutTitle,
      message: l10n.editPastWorkoutConfirm,
      confirmLabel: l10n.editPastWorkoutAction,
      cancelLabel: l10n.cancel,
    );
    if (confirmed && mounted) {
      setState(() => _isEditing = true);
    }
  }

  Future<void> _editStartTime(WorkoutSession session) async {
    final l10n = AppLocalizations.of(context)!;
    final current = session.startedAt?.toLocal() ?? DateTime.now();
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current.isAfter(now) ? now : current,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    final ok = await context
        .read<WorkoutProvider>()
        .updateSessionStartTime(session, combined);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.startTimeCannotBeFuture)),
      );
    }
  }

  Future<void> _editLocation(WorkoutSession session) async {
    final provider = context.read<WorkoutProvider>();
    final picked = await LocationPickerDialog.show(
      context,
      initialLocation: session.location,
      suggestions: provider.locations,
    );
    if (picked == null || !mounted) return;
    await provider.updateSessionLocation(session, picked);
  }

  Future<void> _editName(WorkoutSession session) async {
    final renamed = await RenameWorkoutDialog.show(
      context,
      initialName: session.name,
    );
    if (renamed == null || !mounted) return;
    await context.read<WorkoutProvider>().updateSessionName(session, renamed);
  }

  Future<void> _saveAsProgram(WorkoutSession session) async {
    if (_sets.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final programName = await RenameWorkoutDialog.show(
      context,
      initialName: session.name,
      title: l10n.saveAsProgramTitle,
    );
    if (programName == null || !mounted) return;

    final saved = await context.read<WorkoutProvider>().saveSessionAsTemplate(
          name: programName,
          sets: _sets,
          notes: session.notes,
        );
    if (saved != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.savedAsProgramMessage(saved.name))),
      );
    }
  }

  Future<void> _editSet(WorkoutSet set, {required bool isCardio}) async {
    final result = await EditSetDialog.show(
      context,
      isCardio: isCardio,
      initialReps: set.reps > 0 ? set.reps : null,
      initialWeightKg: set.reps > 0 ? set.weightKg : null,
      initialDurationSeconds: set.durationSeconds,
      initialDistanceKm: set.distanceKm,
      initialNotes: set.notes,
    );
    if (result == null || !mounted) return;

    await context.read<WorkoutProvider>().updateLoggedSet(
          set.copyWith(
            reps: result.reps,
            weightKg: result.weightKg,
            durationSeconds: result.durationSeconds,
            clearDurationSeconds: result.durationSeconds == null,
            distanceKm: result.distanceKm,
            clearDistanceKm: result.distanceKm == null,
            notes: result.notes,
          ),
        );
    if (!mounted) return;
    await context.read<ExerciseProvider>().loadAll();
    await _loadSets();
  }

  Future<void> _addSetForExercise(
    int exerciseId,
    int exerciseOrder,
    int nextSetNumber,
    DateTime sessionDate, {
    required bool isCardio,
  }) async {
    final result = await EditSetDialog.show(context, isCardio: isCardio);
    if (result == null || !mounted) return;

    await context.read<WorkoutProvider>().addLoggedSet(
          WorkoutSet(
            sessionId: widget.sessionId,
            exerciseId: exerciseId,
            exerciseOrder: exerciseOrder,
            setNumber: nextSetNumber,
            reps: result.reps,
            weightKg: result.weightKg,
            durationSeconds: result.durationSeconds,
            distanceKm: result.distanceKm,
            performedAt: sessionDate,
            notes: result.notes,
          ),
        );
    if (!mounted) return;
    await context.read<ExerciseProvider>().loadAll();
    await _loadSets();
  }

  Future<void> _deleteSet(WorkoutSet set) async {
    if (set.id == null) return;
    await context.read<WorkoutProvider>().deleteLoggedSet(set.id!);
    if (!mounted) return;
    await context.read<ExerciseProvider>().loadAll();
    await _loadSets();
  }

  Future<void> _deleteSession(WorkoutSession session) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.deleteWorkoutTitle,
      message: l10n.deleteWorkoutConfirm(session.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    await context.read<WorkoutProvider>().deleteCompletedSession(session.id!);
    if (!mounted) return;
    await context.read<ExerciseProvider>().loadAll();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final workoutProvider = context.watch<WorkoutProvider>();
    final exerciseProvider = context.watch<ExerciseProvider>();
    final session = workoutProvider.completedSessionById(widget.sessionId);

    if (session == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final startedAt = session.startedAt;
    final finishedAt = session.finishedAt;
    final durationMinutes = (startedAt != null && finishedAt != null)
        ? WorkoutFormatters.durationInMinutes(startedAt, finishedAt)
        : null;

    // Group sets by (exerciseOrder, exerciseId) so repeated circuit exercises stay distinct.
    final grouped = <({int order, int exerciseId}), List<WorkoutSet>>{};
    for (final s in _sets) {
      final key = (order: s.exerciseOrder, exerciseId: s.exerciseId);
      (grouped[key] ??= []).add(s);
    }

    return Scaffold(
      appBar: AppBar(
        title: _isEditing
            ? GestureDetector(
                onTap: () => _editName(session),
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
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              )
            : Text(session.name),
        actions: [
          if (_sets.isNotEmpty)
            IconButton(
              tooltip: l10n.saveAsProgramTooltip,
              onPressed: () => _saveAsProgram(session),
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          IconButton(
            tooltip: _isEditing ? l10n.done : l10n.edit,
            onPressed: _toggleEditMode,
            icon: Icon(_isEditing ? Icons.check : Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.delete,
            onPressed: () => _deleteSession(session),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: AppPageContainer(
        child: ListView(
          children: [
          if (_isEditing) ...[
            AppCard.banner(
              context: context,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_note,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.editingModeActive,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          AppCard(
            onTap: _isEditing ? () => _editStartTime(session) : null,
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (startedAt != null)
                        Text(
                          '${WorkoutFormatters.formatDate(startedAt)} · ${WorkoutFormatters.formatTime(startedAt)}',
                          style: theme.textTheme.titleSmall,
                        ),
                      if (durationMinutes != null)
                        Text(
                          l10n.workoutDurationMinutes(durationMinutes),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (_isEditing) const Icon(Icons.schedule),
              ],
            ),
          ),
          if (session.location.isNotEmpty || _isEditing) ...[
            const SizedBox(height: 8),
            AppCard(
              onTap: _isEditing ? () => _editLocation(session) : null,
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      session.location.isNotEmpty
                          ? session.location
                          : l10n.noLocationSet,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: session.location.isNotEmpty
                            ? null
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (_isEditing) const Icon(Icons.edit_outlined),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (_loadingSets)
            const Center(child: CircularProgressIndicator())
          else if (grouped.isEmpty)
            AppCard(
              child: Text(
                l10n.noSetsInWorkout,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            ...grouped.entries.map((entry) {
              final exerciseId = entry.key.exerciseId;
              final sets = entry.value;
              final exercise = exerciseProvider.exerciseById(exerciseId);

              return AppCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ExerciseDetailScreen(exerciseId: exerciseId),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise?.name ?? '#$exerciseId',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...sets.map(
                      (s) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 32,
                              child: Text(
                                '#${s.setNumber}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    WorkoutFormatters.formatSetSummary(s),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  if (s.notes.isNotEmpty)
                                    Text(
                                      s.notes,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (_isEditing) ...[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.edit,
                                onPressed: () => _editSet(
                                  s,
                                  isCardio:
                                      (exercise?.isCardio ?? false) ||
                                          s.isCardioEntry,
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 18),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.delete,
                                onPressed: () => _deleteSet(s),
                                icon: const Icon(Icons.close, size: 18),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => _addSetForExercise(
                          exerciseId,
                          sets.first.exerciseOrder,
                          sets.length + 1,
                          startedAt ?? DateTime.now(),
                          isCardio: exercise?.isCardio ?? false,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.addSet),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
