/// Reusable planned workout template created by the user.
class WorkoutTemplate {
  const WorkoutTemplate({
    this.id,
    required this.name,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String notes;
  final DateTime createdAt;

  WorkoutTemplate copyWith({
    int? id,
    String? name,
    String? notes,
    DateTime? createdAt,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutTemplate &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          notes == other.notes &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, notes, createdAt);
}
