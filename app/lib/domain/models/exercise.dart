// Pure Dart domain model for a user-defined exercise with multi-group links,
// optional rest duration, notes, and tracking metric type (strength vs cardio/time).

import 'package:flutter/foundation.dart';

/// Determines which set fields are tracked and charted for an exercise.
enum ExerciseMetricType {
  strength('strength'),
  cardio('cardio');

  const ExerciseMetricType(this.dbValue);
  final String dbValue;

  static ExerciseMetricType fromDb(String? raw) {
    if (raw?.trim().toLowerCase() == 'cardio') {
      return ExerciseMetricType.cardio;
    }
    return ExerciseMetricType.strength;
  }
}

/// Exercise definition linked to zero or more user-defined [ExerciseGroup]s.
class Exercise {
  const Exercise({
    this.id,
    this.groupIds = const [],
    required this.name,
    this.metricType = ExerciseMetricType.strength,
    this.restSeconds,
    this.notes = '',
    required this.createdAt,
  });

  final int? id;
  final List<int> groupIds;
  final String name;
  final ExerciseMetricType metricType;
  final int? restSeconds;
  final String notes;
  final DateTime createdAt;

  bool get isCardio => metricType == ExerciseMetricType.cardio;

  Exercise copyWith({
    int? id,
    List<int>? groupIds,
    String? name,
    ExerciseMetricType? metricType,
    int? restSeconds,
    bool clearRestSeconds = false,
    String? notes,
    DateTime? createdAt,
  }) {
    return Exercise(
      id: id ?? this.id,
      groupIds: groupIds ?? this.groupIds,
      name: name ?? this.name,
      metricType: metricType ?? this.metricType,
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
          metricType == other.metricType &&
          restSeconds == other.restSeconds &&
          notes == other.notes &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        Object.hashAll(groupIds),
        name,
        metricType,
        restSeconds,
        notes,
        createdAt,
      );
}
