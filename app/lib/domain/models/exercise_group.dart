/// User-defined exercise group (e.g., Legs, Upper Body, Arms).
class ExerciseGroup {
  const ExerciseGroup({
    this.id,
    required this.name,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final DateTime createdAt;

  ExerciseGroup copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
  }) {
    return ExerciseGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExerciseGroup &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, name, createdAt);
}
