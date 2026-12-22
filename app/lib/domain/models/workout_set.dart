// Pure Dart domain model representing a single performed set inside a WorkoutSession.
// Supports both strength sets (reps + kg) and cardio/time sets (duration + optional km).

class WorkoutSet {
  const WorkoutSet({
    this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.exerciseOrder,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    this.durationSeconds,
    this.distanceKm,
    required this.performedAt,
    this.notes = '',
  });

  static const int maxNotesLength = 120;

  final int? id;
  final int sessionId;
  final int exerciseId;
  final int exerciseOrder;
  final int setNumber;
  final int reps;
  final double weightKg;
  final int? durationSeconds;
  final double? distanceKm;
  final DateTime performedAt;
  final String notes;

  bool get isCardioEntry => durationSeconds != null && durationSeconds! > 0;

  WorkoutSet copyWith({
    int? id,
    int? sessionId,
    int? exerciseId,
    int? exerciseOrder,
    int? setNumber,
    int? reps,
    double? weightKg,
    int? durationSeconds,
    bool clearDurationSeconds = false,
    double? distanceKm,
    bool clearDistanceKm = false,
    DateTime? performedAt,
    String? notes,
  }) {
    return WorkoutSet(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      durationSeconds: clearDurationSeconds
          ? null
          : (durationSeconds ?? this.durationSeconds),
      distanceKm: clearDistanceKm ? null : (distanceKm ?? this.distanceKm),
      performedAt: performedAt ?? this.performedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutSet &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sessionId == other.sessionId &&
          exerciseId == other.exerciseId &&
          exerciseOrder == other.exerciseOrder &&
          setNumber == other.setNumber &&
          reps == other.reps &&
          weightKg == other.weightKg &&
          durationSeconds == other.durationSeconds &&
          distanceKm == other.distanceKm &&
          performedAt == other.performedAt &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        sessionId,
        exerciseId,
        exerciseOrder,
        setNumber,
        reps,
        weightKg,
        durationSeconds,
        distanceKm,
        performedAt,
        notes,
      );
}
