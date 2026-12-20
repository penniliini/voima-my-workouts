// Reusable compact card displaying one completed session's date and performed sets
// for an exercise. Shared between ActiveExerciseCard and ExerciseDetailScreen.

import 'package:material_ui/material_ui.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/presentation/widgets/common/app_card.dart';

class ExerciseSessionCard extends StatelessWidget {
  const ExerciseSessionCard({
    super.key,
    required this.session,
  });

  final ExerciseSessionHistory session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            WorkoutFormatters.formatDate(session.sessionDate),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          ...session.sets.map(
            (s) => Text(
              '${s.reps} × ${WorkoutFormatters.formatWeight(s.weightKg)} kg',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
