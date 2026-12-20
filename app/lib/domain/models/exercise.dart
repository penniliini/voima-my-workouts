import 'package:flutter/foundation.dart';

/// Exercise definition linked to zero or more user-defined [ExerciseGroup]s.
class Exercise {
  const Exercise({
    this.id,
    this.groupIds = const [],
    required this.name,
    this.restSeconds,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final List<int> groupIds;
  final String name;
  final int? restSeconds;
  final String notes;
  final DateTime createdAt;

  Exercise copyWith({
    int? id,
    List<int>? groupIds,
    String? name,
    int? restSeconds,
    bool clearRestSeconds = false,
    String? notes,
    DateTime? createdAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      groupIds: groupIds ?? this.groupIds,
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
          listEquals(groupIds, other.groupIds) &&
          name == other.name &&
          restSeconds == other.restSeconds &&
          notes == other.notes &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        Object.hashAll(groupIds),
        name,
        restSeconds,
        notes,
        createdAt,
      );
}
