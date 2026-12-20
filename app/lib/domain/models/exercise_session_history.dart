// Pure Dart read model grouping all performed sets of one exercise
// from a single completed workout session (used for side-by-side history cards).

import 'package:voima/domain/models/workout_set.dart';

class ExerciseSessionHistory {
  const ExerciseSessionHistory({
    required this.sessionId,
    required this.sessionDate,
    required this.sets,
  });

  final int sessionId;
  final DateTime sessionDate;
  final List<WorkoutSet> sets;
}
