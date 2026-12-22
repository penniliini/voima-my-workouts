// SQLite implementation of WorkoutRepository for templates, sessions, and sets.
// Manages drag-and-drop template ordering, planned/completed sessions, and exercise history.

import 'package:sqflite/sqflite.dart';
import 'package:voima/domain/models/exercise_session_history.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

/// SQLite implementation of [WorkoutRepository].
class SqliteWorkoutRepository implements WorkoutRepository {
  SqliteWorkoutRepository(this._db);

  final Database _db;

  @override
  Future<List<WorkoutTemplate>> getAllTemplates() async {
    final rows = await _db.query(
      'workout_templates',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(_templateFromMap).toList();
  }

  @override
  Future<List<TemplateExercise>> getTemplateExercises(int templateId) async {
    final rows = await _db.query(
      'template_exercises',
      where: 'template_id = ?',
      whereArgs: [templateId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(_templateExerciseFromMap).toList();
  }

  @override
  Future<WorkoutTemplate> saveTemplate(
    WorkoutTemplate template,
    List<TemplateExercise> exercises,
  ) async {
    return _db.transaction((txn) async {
      final int templateId;
      final int sortOrder;

      if (template.id == null) {
        final maxRows = await txn.rawQuery(
          'SELECT COALESCE(MAX(sort_order), -1) AS max_order FROM workout_templates',
        );
        sortOrder = (maxRows.first['max_order']! as int) + 1;
        templateId = await txn.insert('workout_templates', {
          'name': template.name.trim(),
          'notes': template.notes,
          'sort_order': sortOrder,
          'created_at': template.createdAt.toUtc().toIso8601String(),
        });
      } else {
        templateId = template.id!;
        sortOrder = template.sortOrder;
        await txn.update(
          'workout_templates',
          {
            'name': template.name.trim(),
            'notes': template.notes,
          },
          where: 'id = ?',
          whereArgs: [templateId],
        );
        await txn.delete(
          'template_exercises',
          where: 'template_id = ?',
          whereArgs: [templateId],
        );
      }

      for (var i = 0; i < exercises.length; i++) {
        final item = exercises[i];
        await txn.insert('template_exercises', {
          'template_id': templateId,
          'exercise_id': item.exerciseId,
          'sort_order': i,
          'target_sets': item.targetSets,
          'target_reps_min': item.targetRepsMin,
          'target_reps_max': item.targetRepsMax,
        });
      }

      return template.copyWith(
        id: templateId,
        name: template.name.trim(),
        sortOrder: sortOrder,
      );
    });
  }

  @override
  Future<void> reorderTemplates(List<int> orderedTemplateIds) async {
    await _db.transaction((txn) async {
      for (var i = 0; i < orderedTemplateIds.length; i++) {
        await txn.update(
          'workout_templates',
          {'sort_order': i},
          where: 'id = ?',
          whereArgs: [orderedTemplateIds[i]],
        );
      }
    });
  }

  @override
  Future<void> deleteTemplate(int id) async {
    await _db.delete(
      'workout_templates',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<WorkoutSession>> getPlannedSessions() async {
    final rows = await _db.query(
      'workout_sessions',
      where: 'started_at IS NULL AND finished_at IS NULL',
      orderBy: 'planned_for ASC, id ASC',
    );
    return rows.map(_sessionFromMap).toList();
  }

  @override
  Future<WorkoutSession?> getActiveSession() async {
    final rows = await _db.query(
      'workout_sessions',
      where: 'started_at IS NOT NULL AND finished_at IS NULL',
      orderBy: 'started_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _sessionFromMap(rows.first);
  }

  @override
  Future<List<WorkoutSession>> getCompletedSessions() async {
    final rows = await _db.query(
      'workout_sessions',
      where: 'finished_at IS NOT NULL',
      orderBy: 'started_at DESC, finished_at DESC',
    );
    return rows.map(_sessionFromMap).toList();
  }

  @override
  Future<WorkoutSession?> getLatestCompletedSession() async {
    final rows = await _db.query(
      'workout_sessions',
      where: 'finished_at IS NOT NULL',
      orderBy: 'started_at DESC, finished_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _sessionFromMap(rows.first);
  }

  @override
  Future<WorkoutSession?> getSessionById(int id) async {
    final rows = await _db.query(
      'workout_sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _sessionFromMap(rows.first);
  }

  @override
  Future<WorkoutSession> createSession(WorkoutSession session) async {
    final trimmedName = session.name.trim();
    final trimmedLocation = session.location.trim();
    final id = await _db.insert('workout_sessions', {
      'template_id': session.templateId,
      'name': trimmedName,
      'location': trimmedLocation,
      'planned_for': session.plannedFor?.toUtc().toIso8601String(),
      'started_at': session.startedAt?.toUtc().toIso8601String(),
      'finished_at': session.finishedAt?.toUtc().toIso8601String(),
      'notes': session.notes,
    });
    return session.copyWith(
      id: id,
      name: trimmedName,
      location: trimmedLocation,
    );
  }

  @override
  Future<void> updateSession(WorkoutSession session) async {
    await _db.update(
      'workout_sessions',
      {
        'template_id': session.templateId,
        'name': session.name.trim(),
        'location': session.location.trim(),
        'planned_for': session.plannedFor?.toUtc().toIso8601String(),
        'started_at': session.startedAt?.toUtc().toIso8601String(),
        'finished_at': session.finishedAt?.toUtc().toIso8601String(),
        'notes': session.notes,
      },
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  @override
  Future<void> deleteSession(int id) async {
    await _db.delete(
      'workout_sessions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<String>> getDistinctLocations() async {
    final rows = await _db.rawQuery(
      '''
      SELECT DISTINCT location
      FROM workout_sessions
      WHERE TRIM(location) != ''
      ORDER BY location COLLATE NOCASE ASC
      ''',
    );
    return rows
        .map((r) => (r['location'] as String? ?? '').trim())
        .where((loc) => loc.isNotEmpty)
        .toList();
  }

  @override
  Future<List<WorkoutSet>> getSetsForSession(int sessionId) async {
    final rows = await _db.query(
      'workout_sets',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'exercise_order ASC, set_number ASC',
    );
    return rows.map(_setFromMap).toList();
  }

  @override
  Future<WorkoutSet> addSet(WorkoutSet set) async {
    final id = await _db.insert('workout_sets', {
      'session_id': set.sessionId,
      'exercise_id': set.exerciseId,
      'exercise_order': set.exerciseOrder,
      'set_number': set.setNumber,
      'reps': set.reps,
      'weight_kg': set.weightKg,
      'duration_seconds': set.durationSeconds,
      'distance_km': set.distanceKm,
      'performed_at': set.performedAt.toUtc().toIso8601String(),
      'notes': set.notes.trim(),
    });
    return set.copyWith(id: id, notes: set.notes.trim());
  }

  @override
  Future<void> updateSet(WorkoutSet set) async {
    await _db.update(
      'workout_sets',
      {
        'exercise_order': set.exerciseOrder,
        'set_number': set.setNumber,
        'reps': set.reps,
        'weight_kg': set.weightKg,
        'duration_seconds': set.durationSeconds,
        'distance_km': set.distanceKm,
        'performed_at': set.performedAt.toUtc().toIso8601String(),
        'notes': set.notes.trim(),
      },
      where: 'id = ?',
      whereArgs: [set.id],
    );
  }

  @override
  Future<void> deleteSet(int id) async {
    await _db.delete(
      'workout_sets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<WorkoutSet>> getSetsForExercise(int exerciseId) async {
    final rows = await _db.query(
      'workout_sets',
      where: 'exercise_id = ?',
      whereArgs: [exerciseId],
      orderBy: 'performed_at ASC, set_number ASC',
    );
    return rows.map(_setFromMap).toList();
  }

  @override
  Future<List<WorkoutSet>> getLatestSessionSetsForExercise(
    int exerciseId,
  ) async {
    final recent = await getRecentSessionHistoryForExercise(
      exerciseId,
      limit: 1,
    );
    return recent.isEmpty ? const [] : recent.first.sets;
  }

  @override
  Future<List<ExerciseSessionHistory>> getRecentSessionHistoryForExercise(
    int exerciseId, {
    int limit = 2,
  }) async {
    final sessionRows = await _db.rawQuery(
      '''
      SELECT DISTINCT s.id AS session_id, s.started_at
      FROM workout_sets ws
      INNER JOIN workout_sessions s ON s.id = ws.session_id
      WHERE ws.exercise_id = ? AND s.finished_at IS NOT NULL
      ORDER BY s.started_at DESC
      LIMIT ?
      ''',
      [exerciseId, limit],
    );

    if (sessionRows.isEmpty) return const [];

    final result = <ExerciseSessionHistory>[];
    for (final row in sessionRows) {
      final sessionId = row['session_id']! as int;
      final startedAtRaw = row['started_at'] as String?;
      final setRows = await _db.query(
        'workout_sets',
        where: 'session_id = ? AND exercise_id = ?',
        whereArgs: [sessionId, exerciseId],
        orderBy: 'set_number ASC',
      );
      final sets = setRows.map(_setFromMap).toList();
      if (sets.isEmpty) continue;
      final sessionDate = startedAtRaw != null
          ? DateTime.parse(startedAtRaw)
          : sets.first.performedAt;
      result.add(
        ExerciseSessionHistory(
          sessionId: sessionId,
          sessionDate: sessionDate,
          sets: sets,
        ),
      );
    }
    return result;
  }

  WorkoutTemplate _templateFromMap(Map<String, Object?> row) {
    return WorkoutTemplate(
      id: row['id']! as int,
      name: row['name']! as String,
      notes: (row['notes'] as String?) ?? '',
      sortOrder: (row['sort_order'] as int?) ?? 0,
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }

  TemplateExercise _templateExerciseFromMap(Map<String, Object?> row) {
    return TemplateExercise(
      id: row['id']! as int,
      templateId: row['template_id']! as int,
      exerciseId: row['exercise_id']! as int,
      sortOrder: row['sort_order']! as int,
      targetSets: row['target_sets']! as int,
      targetRepsMin: row['target_reps_min'] as int?,
      targetRepsMax: row['target_reps_max'] as int?,
    );
  }

  WorkoutSession _sessionFromMap(Map<String, Object?> row) {
    final plannedForRaw = row['planned_for'] as String?;
    final startedAtRaw = row['started_at'] as String?;
    final finishedAtRaw = row['finished_at'] as String?;
    return WorkoutSession(
      id: row['id']! as int,
      templateId: row['template_id'] as int?,
      name: row['name']! as String,
      location: (row['location'] as String?) ?? '',
      plannedFor: plannedForRaw != null ? DateTime.parse(plannedForRaw) : null,
      startedAt: startedAtRaw != null ? DateTime.parse(startedAtRaw) : null,
      finishedAt: finishedAtRaw != null ? DateTime.parse(finishedAtRaw) : null,
      notes: (row['notes'] as String?) ?? '',
    );
  }

  WorkoutSet _setFromMap(Map<String, Object?> row) {
    final distanceRaw = row['distance_km'];
    return WorkoutSet(
      id: row['id']! as int,
      sessionId: row['session_id']! as int,
      exerciseId: row['exercise_id']! as int,
      exerciseOrder: row['exercise_order']! as int,
      setNumber: row['set_number']! as int,
      reps: row['reps']! as int,
      weightKg: (row['weight_kg']! as num).toDouble(),
      durationSeconds: row['duration_seconds'] as int?,
      distanceKm: distanceRaw != null ? (distanceRaw as num).toDouble() : null,
      performedAt: DateTime.parse(row['performed_at']! as String),
      notes: (row['notes'] as String?) ?? '',
    );
  }
}
