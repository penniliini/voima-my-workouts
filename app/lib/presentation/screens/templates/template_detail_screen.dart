// Read-only preview screen for a saved workout template showing its notes
// and ordered exercise list, with actions to edit or start an extempore workout.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/l10n/app_localizations.dart';
import 'package:voima/presentation/screens/templates/template_editor_screen.dart';
import 'package:voima/presentation/screens/workouts/active_workout_screen.dart';
import 'package:voima/presentation/state/active_workout_provider.dart';
import 'package:voima/presentation/state/exercise_provider.dart';
import 'package:voima/presentation/state/workout_provider.dart';
import 'package:voima/presentation/widgets/common/app_button.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';
import 'package:voima/presentation/widgets/common/app_page_container.dart';

class TemplateDetailScreen extends StatelessWidget {
  const TemplateDetailScreen({
    super.key,
    required this.templateId,
  });

  final int templateId;

  Future<void> _openEditor(
    BuildContext context,
    WorkoutTemplate template,
    List<TemplateExercise> exercises,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemplateEditorScreen(
          existingTemplate: template,
          initialExercises: List<TemplateExercise>.of(exercises),
        ),
      ),
    );
  }

  Future<void> _startWorkout(
    BuildContext context,
    WorkoutTemplate template,
  ) async {
    await context
        .read<ActiveWorkoutProvider>()
        .startFromTemplate(template.id!, template.name);
    if (!context.mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final workoutProvider = context.watch<WorkoutProvider>();
    final exerciseProvider = context.watch<ExerciseProvider>();

    final template = workoutProvider.templates
        .where((t) => t.id == templateId)
        .firstOrNull;
    if (template == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final exercises = workoutProvider.exercisesForTemplate(template.id!);

    return Scaffold(
      appBar: AppBar(
        title: Text(template.name),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            onPressed: () => _openEditor(context, template, exercises),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: AppPageContainer(
        bottomPadding: 0,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                if (template.notes.isNotEmpty) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.notesLabel, style: theme.textTheme.labelLarge),
                        const SizedBox(height: 4),
                        Text(template.notes, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  l10n.programExercisesLabel,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (exercises.isEmpty)
                  AppCard(
                    child: Text(
                      l10n.programExercisesEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ...List.generate(exercises.length, (index) {
                    final item = exercises[index];
                    final exercise =
                        exerciseProvider.exerciseById(item.exerciseId);
                    final repRange = WorkoutFormatters.formatRepRange(
                      item.targetRepsMin,
                      item.targetRepsMax,
                    );
                    final planText = repRange != null
                        ? '${item.targetSets} × $repRange'
                        : l10n.targetSetsShort(item.targetSets);

                    return AppCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${index + 1}.',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              exercise?.name ?? '#${item.exerciseId}',
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            planText,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: AppButton(
                  label: l10n.startWorkout,
                  icon: Icons.play_arrow,
                  onPressed: () => _startWorkout(context, template),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
