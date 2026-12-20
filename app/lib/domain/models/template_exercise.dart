// Pure Dart domain model representing an ordered exercise inside a WorkoutTemplate
// including target set count and optional target rep range (e.g. 8-12).

class TemplateExercise {
  const TemplateExercise({
    this.id,
    required this.templateId,
    required this.exerciseId,
    required this.sortOrder,
    required this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
  });

  final int? id;
  final int templateId;
  final int exerciseId;
  final int sortOrder;
  final int targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;

  TemplateExercise copyWith({
    int? id,
    int? templateId,
    int? exerciseId,
    int? sortOrder,
    int? targetSets,
    int? targetRepsMin,
    bool clearTargetRepsMin = false,
    int? targetRepsMax,
    bool clearTargetRepsMax = false,
  }) {
    return TemplateExercise(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetRepsMin:
          clearTargetRepsMin ? null : (targetRepsMin ?? this.targetRepsMin),
      targetRepsMax:
          clearTargetRepsMax ? null : (targetRepsMax ?? this.targetRepsMax),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateExercise &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          templateId == other.templateId &&
          exerciseId == other.exerciseId &&
          sortOrder == other.sortOrder &&
          targetSets == other.targetSets &&
          targetRepsMin == other.targetRepsMin &&
          targetRepsMax == other.targetRepsMax;

  @override
  int get hashCode => Object.hash(
        id,
        templateId,
        exerciseId,
        sortOrder,
        targetSets,
        targetRepsMin,
        targetRepsMax,
      );
}
