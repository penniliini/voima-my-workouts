// SQLite implementation of ExerciseRepository for user-defined groups and exercises.
// Handles many-to-many group links and frequency-first exercise ordering.

import 'package:sqflite/sqflite.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';

/// SQLite implementation of [ExerciseRepository].
///
/// Exercises are sorted by most frequently performed sessions first,
/// and linked to zero or more groups via `exercise_group_links`.
class SqliteExerciseRepository implements ExerciseRepository {
  SqliteExerciseRepository(this._db);

  final Database _db;

  @override
  Future<List<ExerciseGroup>> getAllGroups() async {
    final rows = await _db.query(
      'exercise_groups',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_groupFromMap).toList();
  }

  @override
  Future<ExerciseGroup> createGroup(ExerciseGroup group) async {
    final id = await _db.insert('exercise_groups', {
      'name': group.name.trim(),
      'created_at': group.createdAt.toUtc().toIso8601String(),
    });
    return group.copyWith(id: id, name: group.name.trim());
  }

  @override
  Future<void> updateGroup(ExerciseGroup group) async {
    await _db.update(
      'exercise_groups',
      {'name': group.name.trim()},
      where: 'id = ?',
      whereArgs: [group.id],
    );
  }

  @override
  Future<void> deleteGroup(int id) async {
    await _db.delete(
      'exercise_groups',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<Exercise>> getAllExercises({int? groupId}) async {
    final String query;
    final List<Object?> args;

    if (groupId != null) {
      query = '''
        SELECT e.*
        FROM exercises e
        INNER JOIN exercise_group_links l ON l.exercise_id = e.id
        LEFT JOIN workout_sets ws ON ws.exercise_id = e.id
        WHERE l.group_id = ?
        GROUP BY e.id
        ORDER BY COUNT(DISTINCT ws.session_id) DESC,
                 COUNT(ws.id) DESC,
                 e.name COLLATE NOCASE ASC
      ''';
      args = [groupId];
    } else {
      query = '''
        SELECT e.*
        FROM exercises e
        LEFT JOIN workout_sets ws ON ws.exercise_id = e.id
        GROUP BY e.id
        ORDER BY COUNT(DISTINCT ws.session_id) DESC,
                 COUNT(ws.id) DESC,
                 e.name COLLATE NOCASE ASC
      ''';
      args = const [];
    }

    final rows = await _db.rawQuery(query, args);
    final linksByExercise = await _loadAllGroupLinks();

    return rows.map((row) {
      final id = row['id']! as int;
      return _exerciseFromMap(row, linksByExercise[id] ?? const []);
    }).toList();
  }

  @override
  Future<Exercise?> getExerciseById(int id) async {
    final rows = await _db.query(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final linkRows = await _db.query(
      'exercise_group_links',
      columns: ['group_id'],
      where: 'exercise_id = ?',
      whereArgs: [id],
      orderBy: 'group_id ASC',
    );
    final groupIds = linkRows.map((r) => r['group_id']! as int).toList();
    return _exerciseFromMap(rows.first, groupIds);
  }

  @override
  Future<Exercise> createExercise(Exercise exercise) async {
    final uniqueGroupIds = exercise.groupIds.toSet().toList()..sort();
    return _db.transaction((txn) async {
      final id = await txn.insert('exercises', {
        'name': exercise.name.trim(),
        'metric_type': exercise.metricType.dbValue,
        'rest_seconds': exercise.restSeconds,
        'notes': exercise.notes,
        'created_at': exercise.createdAt.toUtc().toIso8601String(),
      });

      for (final groupId in uniqueGroupIds) {
        await txn.insert('exercise_group_links', {
          'exercise_id': id,
          'group_id': groupId,
        });
      }

      return exercise.copyWith(
        id: id,
        name: exercise.name.trim(),
        groupIds: uniqueGroupIds,
      );
    });
  }

  @override
  Future<void> updateExercise(Exercise exercise) async {
    final uniqueGroupIds = exercise.groupIds.toSet().toList()..sort();
    await _db.transaction((txn) async {
      await txn.update(
        'exercises',
        {
          'name': exercise.name.trim(),
          'metric_type': exercise.metricType.dbValue,
          'rest_seconds': exercise.restSeconds,
          'notes': exercise.notes,
        },
        where: 'id = ?',
        whereArgs: [exercise.id],
      );

      await txn.delete(
        'exercise_group_links',
        where: 'exercise_id = ?',
        whereArgs: [exercise.id],
      );

      for (final groupId in uniqueGroupIds) {
        await txn.insert('exercise_group_links', {
          'exercise_id': exercise.id,
          'group_id': groupId,
        });
      }
    });
  }

  @override
  Future<void> deleteExercise(int id) async {
    await _db.delete(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<int, List<int>>> _loadAllGroupLinks() async {
    final rows = await _db.query(
      'exercise_group_links',
      orderBy: 'group_id ASC',
    );
    final map = <int, List<int>>{};
    for (final row in rows) {
      final exerciseId = row['exercise_id']! as int;
      final groupId = row['group_id']! as int;
      (map[exerciseId] ??= []).add(groupId);
    }
    return map;
  }

  ExerciseGroup _groupFromMap(Map<String, Object?> row) {
    return ExerciseGroup(
      id: row['id']! as int,
      name: row['name']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }

  Exercise _exerciseFromMap(Map<String, Object?> row, List<int> groupIds) {
    return Exercise(
      id: row['id']! as int,
      groupIds: groupIds,
      name: row['name']! as String,
      metricType: ExerciseMetricType.fromDb(row['metric_type'] as String?),
      restSeconds: row['rest_seconds'] as int?,
      notes: (row['notes'] as String?) ?? '',
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }
}
