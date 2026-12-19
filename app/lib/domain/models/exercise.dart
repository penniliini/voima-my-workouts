/// Exercise definition belonging optionally to a user-defined [ExerciseGroup].
class Exercise {
  const Exercise({
    this.id,
    this.groupId,
    required this.name,
    this.restSeconds,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final int? groupId;
  final String name;
  final int? restSeconds;
  final String notes;
  final DateTime createdAt;

  Exercise copyWith({
    int? id,
    int? groupId,
    bool clearGroupId = false,
    String? name,
    int? restSeconds,
    bool clearRestSeconds = false,
    String? notes,
    DateTime? createdAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      groupId: clearGroupId ? null : (groupId ?? this.groupId),
      name: name ?? this.name,
      restSeconds: clearRestSeconds ? null : (restSeconds ?? this.restSeconds),
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Exercise &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          groupId == other.groupId &&
          name == other.name &&
          restSeconds == other.restSeconds &&
          notes == other.notes &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, groupId, name, restSeconds, notes, createdAt);
}
