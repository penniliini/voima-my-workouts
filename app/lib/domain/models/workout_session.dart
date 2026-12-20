/// Scheduled, active, or completed workout session.
///
/// Lifecycle states:
/// - Scheduled (planned): [plannedFor] != null, [startedAt] == null, [finishedAt] == null
/// - Active (in progress): [startedAt] != null, [finishedAt] == null
/// - Completed (history): [startedAt] != null, [finishedAt] != null
///
/// A null [templateId] represents a Free Workout started without a template.
class WorkoutSession {
  const WorkoutSession({
    this.id,
    this.templateId,
    required this.name,
    this.plannedFor,
    this.startedAt,
    this.finishedAt,
    this.notes = '',
  });

  final int? id;
  final int? templateId;
  final String name;
  final DateTime? plannedFor;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String notes;

  bool get isFreeWorkout => templateId == null;
  bool get isPlanned => startedAt == null && finishedAt == null;
  bool get isActive => startedAt != null && finishedAt == null;
  bool get isCompleted => finishedAt != null;

  WorkoutSession copyWith({
    int? id,
    int? templateId,
    bool clearTemplateId = false,
    String? name,
    DateTime? plannedFor,
    bool clearPlannedFor = false,
    DateTime? startedAt,
    bool clearStartedAt = false,
    DateTime? finishedAt,
    bool clearFinishedAt = false,
    String? notes,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      templateId: clearTemplateId ? null : (templateId ?? this.templateId),
      name: name ?? this.name,
      plannedFor: clearPlannedFor ? null : (plannedFor ?? this.plannedFor),
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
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
          plannedFor == other.plannedFor &&
          startedAt == other.startedAt &&
          finishedAt == other.finishedAt &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        templateId,
        name,
        plannedFor,
        startedAt,
        finishedAt,
        notes,
      );
}
