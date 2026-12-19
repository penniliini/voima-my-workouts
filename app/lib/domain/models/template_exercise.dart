/// Ordered exercise entry inside a [WorkoutTemplate].
class TemplateExercise {
  const TemplateExercise({
    this.id,
    required this.templateId,
    required this.exerciseId,
    required this.sortOrder,
    required this.targetSets,
  });

  final int? id;
  final int templateId;
  final int exerciseId;
  final int sortOrder;
  final int targetSets;

  TemplateExercise copyWith({
    int? id,
    int? templateId,
    int? exerciseId,
    int? sortOrder,
    int? targetSets,
  }) {
    return TemplateExercise(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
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
          targetSets == other.targetSets;

  @override
  int get hashCode =>
      Object.hash(id, templateId, exerciseId, sortOrder, targetSets);
}
