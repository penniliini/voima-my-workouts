/// Single performed set recorded inside a [WorkoutSession].
class WorkoutSet {
  const WorkoutSet({
    this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.exerciseOrder,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    required this.performedAt,
  });

  final int? id;
  final int sessionId;
  final int exerciseId;
  final int exerciseOrder;
  final int setNumber;
  final int reps;
  final double weightKg;
  final DateTime performedAt;

  WorkoutSet copyWith({
    int? id,
    int? sessionId,
    int? exerciseId,
    int? exerciseOrder,
    int? setNumber,
    int? reps,
    double? weightKg,
    DateTime? performedAt,
  }) {
    return WorkoutSet(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseOrder: exerciseOrder ?? this.exerciseOrder,
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      performedAt: performedAt ?? this.performedAt,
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
          performedAt == other.performedAt;

  @override
  int get hashCode => Object.hash(
        id,
        sessionId,
        exerciseId,
        exerciseOrder,
        setNumber,
        reps,
        weightKg,
        performedAt,
      );
}
