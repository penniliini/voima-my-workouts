// Renders the Workouts tab: active workout resume banner, latest completed workout,
// Free Workout trigger, schedule action, and upcoming planned workouts list.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/workouts/active_workout_screen.dart';
import 'package:voima/presentation/screens/workouts/schedule_workout_sheet.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_page_container.dart';
import 'package:voima/presentation/widgets/common/confirm_dialog.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  Future<void> _openActiveScreen(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ActiveWorkoutScreen(),
      ),
    );
    if (!context.mounted) return;
    await context.read<WorkoutProvider>().loadAll();
    if (!context.mounted) return;
    await context.read<ExerciseProvider>().loadAll();
  }

  Future<void> _startFreeWorkout(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final activeProvider = context.read<ActiveWorkoutProvider>();
    if (!activeProvider.hasActiveWorkout) {
      await activeProvider.startFreeWorkout(l10n.freeWorkoutDefaultName);
    }
    if (context.mounted) {
      await _openActiveScreen(context);
    }
  }

  Future<void> _startFromTemplate(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final templates = context.read<WorkoutProvider>().templates;
    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noTemplatesAvailable)),
      );
      return;
    }

    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.startFromTemplate,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...templates.map(
              (t) => AppCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.zero,
                onTap: () => Navigator.of(sheetContext).pop(t.id),
                child: ListTile(
                  title: Text(t.name),
                  trailing: const Icon(Icons.play_arrow),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected == null || !context.mounted) return;
    final template = templates.firstWhere((t) => t.id == selected);
    await context
        .read<ActiveWorkoutProvider>()
        .startFromTemplate(template.id!, template.name);
    if (context.mounted) {
      await _openActiveScreen(context);
    }
  }

  Future<void> _startPlannedWorkout(
    BuildContext context,
    WorkoutSession planned,
  ) async {
    final activeProvider = context.read<ActiveWorkoutProvider>();
    await activeProvider.startPlannedSession(planned);
    if (context.mounted) {
      await _openActiveScreen(context);
    }
  }

  Future<void> _deletePlanned(
    BuildContext context,
    WorkoutSession planned,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: l10n.deleteScheduledWorkout,
      message: l10n.deleteScheduledWorkoutConfirm(planned.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context
          .read<WorkoutProvider>()
          .deleteScheduledWorkout(planned.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final workoutProvider = context.watch<WorkoutProvider>();
    final activeProvider = context.watch<ActiveWorkoutProvider>();
    final latest = workoutProvider.latestCompletedSession;
    final planned = workoutProvider.plannedSessions;

    return AppPageContainer(
      child: ListView(
        children: [
        if (activeProvider.hasActiveWorkout) ...[
          AppCard.banner(
            context: context,
            onTap: () => _openActiveScreen(context),
            child: Row(
              children: [
                Icon(Icons.play_circle_fill, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.activeWorkoutBannerTitle,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        activeProvider.session!.name,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                Text(
                  l10n.resumeWorkout,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.lastWorkoutLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              if (latest == null)
                Text(
                  l10n.noWorkoutsYet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        latest.name,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (latest.startedAt != null)
                      Text(
                        WorkoutFormatters.formatDate(latest.startedAt!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: l10n.startFromTemplate,
          icon: Icons.play_arrow,
          onPressed: () => _startFromTemplate(context),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.startFreeWorkout,
                icon: Icons.bolt,
                isOutlined: true,
                onPressed: () => _startFreeWorkout(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                label: l10n.scheduleWorkout,
                icon: Icons.calendar_month_outlined,
                isOutlined: true,
                onPressed: () => ScheduleWorkoutSheet.show(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          l10n.scheduledWorkoutsTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (planned.isEmpty)
          AppCard(
            child: Text(
              l10n.noScheduledWorkouts,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...planned.map((session) {
            final exerciseCount = session.templateId != null
                ? workoutProvider
                    .exercisesForTemplate(session.templateId!)
                    .length
                : 0;
            final dateText = session.plannedFor != null
                ? WorkoutFormatters.formatDate(session.plannedFor!)
                : '';

            return AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (dateText.isNotEmpty) dateText,
                                if (session.location.isNotEmpty)
                                  session.location,
                                if (exerciseCount > 0)
                                  l10n.exercisesCountSummary(exerciseCount),
                              ].join(' · '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.delete,
                        onPressed: () => _deletePlanned(context, session),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: l10n.startWorkout,
                    icon: Icons.play_arrow,
                    onPressed: () => _startPlannedWorkout(context, session),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
