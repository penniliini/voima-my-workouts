/// Reusable planned workout template ordered by user-defined [sortOrder].
class WorkoutTemplate {
  const WorkoutTemplate({
    this.id,
    required this.name,
    this.notes = '',
    this.sortOrder = 0,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String notes;
  final int sortOrder;
  final DateTime createdAt;

  WorkoutTemplate copyWith({
    int? id,
    String? name,
    String? notes,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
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
          sortOrder == other.sortOrder &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, notes, sortOrder, createdAt);
}
