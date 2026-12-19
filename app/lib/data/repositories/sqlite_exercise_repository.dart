import 'package:sqflite/sqflite.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';

/// SQLite implementation of [ExerciseRepository].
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
    final rows = await _db.query(
      'exercises',
      where: groupId != null ? 'group_id = ?' : null,
      whereArgs: groupId != null ? [groupId] : null,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_exerciseFromMap).toList();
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
    return _exerciseFromMap(rows.first);
  }

  @override
  Future<Exercise> createExercise(Exercise exercise) async {
    final id = await _db.insert('exercises', {
      'group_id': exercise.groupId,
      'name': exercise.name.trim(),
      'rest_seconds': exercise.restSeconds,
      'notes': exercise.notes,
      'created_at': exercise.createdAt.toUtc().toIso8601String(),
    });
    return exercise.copyWith(id: id, name: exercise.name.trim());
  }

  @override
  Future<void> updateExercise(Exercise exercise) async {
    await _db.update(
      'exercises',
      {
        'group_id': exercise.groupId,
        'name': exercise.name.trim(),
        'rest_seconds': exercise.restSeconds,
        'notes': exercise.notes,
      },
      where: 'id = ?',
      whereArgs: [exercise.id],
    );
  }

  @override
  Future<void> deleteExercise(int id) async {
    await _db.delete(
      'exercises',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  ExerciseGroup _groupFromMap(Map<String, Object?> row) {
    return ExerciseGroup(
      id: row['id']! as int,
      name: row['name']! as String,
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }

  Exercise _exerciseFromMap(Map<String, Object?> row) {
    return Exercise(
      id: row['id']! as int,
      groupId: row['group_id'] as int?,
      name: row['name']! as String,
      restSeconds: row['rest_seconds'] as int?,
      notes: (row['notes'] as String?) ?? '',
      createdAt: DateTime.parse(row['created_at']! as String),
    );
  }
}
