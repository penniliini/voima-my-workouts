/// Recorded or currently active workout session.
///
/// A null [templateId] represents a Free Workout started without a template.
/// A null [finishedAt] indicates the workout is currently in progress.
class WorkoutSession {
  const WorkoutSession({
    this.id,
    this.templateId,
    required this.name,
    required this.startedAt,
    this.finishedAt,
    this.notes = '',
  });

  final int? id;
  final int? templateId;
  final String name;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String notes;

  bool get isFreeWorkout => templateId == null;
  bool get isCompleted => finishedAt != null;

  WorkoutSession copyWith({
    int? id,
    int? templateId,
    bool clearTemplateId = false,
    String? name,
    DateTime? startedAt,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
    String? notes,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      templateId: clearTemplateId ? null : (templateId ?? this.templateId),
      name: name ?? this.name,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: clearFinishedAt ? null : (finishedAt ?? this.finishedAt),
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          templateId == other.templateId &&
          name == other.name &&
          startedAt == other.startedAt &&
          finishedAt == other.finishedAt &&
          notes == other.notes;

  @override
  int get hashCode =>
      Object.hash(id, templateId, name, startedAt, finishedAt, notes);
}
