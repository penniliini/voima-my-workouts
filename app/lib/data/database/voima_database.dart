// Opens and migrates the local SQLite database (7 relational tables with foreign keys).
// Supports mobile (sqflite), desktop (sqflite_common_ffi), and in-memory unit tests.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class VoimaDatabase {
  VoimaDatabase._();

  static const String _databaseName = 'voima.db';
  static const int _databaseVersion = 7;

  /// Opens the persistent on-device SQLite database on Android, iOS, and Desktop.
  static Future<Database> open() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      final supportDir = await getApplicationSupportDirectory();
      final path = p.join(supportDir.path, _databaseName);
      return databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          onConfigure: _onConfigure,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Opens an isolated in-memory SQLite database (used in unit tests).
  static Future<Database> openInMemory(DatabaseFactory factory) {
    return factory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        singleInstance: false,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  /// Exposes schema upgrade logic for migration unit tests.
  static Future<void> upgradeForTest(
    Database db,
    int oldVersion,
    int newVersion,
  ) =>
      _onUpgrade(db, oldVersion, newVersion);

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercise_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL COLLATE NOCASE,
        metric_type TEXT NOT NULL DEFAULT 'strength',
        rest_seconds INTEGER,
        notes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_group_links (
        exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
        group_id INTEGER NOT NULL REFERENCES exercise_groups(id) ON DELETE CASCADE,
        PRIMARY KEY (exercise_id, group_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_templates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE template_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        template_id INTEGER NOT NULL REFERENCES workout_templates(id) ON DELETE CASCADE,
        exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
        sort_order INTEGER NOT NULL,
        target_sets INTEGER NOT NULL DEFAULT 3,
        target_reps_min INTEGER,
        target_reps_max INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        template_id INTEGER REFERENCES workout_templates(id) ON DELETE SET NULL,
        name TEXT NOT NULL,
        location TEXT NOT NULL DEFAULT '',
        planned_for TEXT,
        started_at TEXT,
        finished_at TEXT,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
        exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
        exercise_order INTEGER NOT NULL,
        set_number INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight_kg REAL NOT NULL,
        duration_seconds INTEGER,
        distance_km REAL,
        performed_at TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');

    await _createIndexes(db);
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exercise_group_links (
          exercise_id INTEGER NOT NULL REFERENCES exercises(id) ON DELETE CASCADE,
          group_id INTEGER NOT NULL REFERENCES exercise_groups(id) ON DELETE CASCADE,
          PRIMARY KEY (exercise_id, group_id)
        )
      ''');

      // Migrate legacy single group_id links if present on v1 databases.
      final columns = await db.rawQuery('PRAGMA table_info(exercises)');
      final hasLegacyGroupId = columns.any((c) => c['name'] == 'group_id');
      if (hasLegacyGroupId) {
        await db.execute('''
          INSERT OR IGNORE INTO exercise_group_links (exercise_id, group_id)
          SELECT id, group_id FROM exercises WHERE group_id IS NOT NULL
        ''');
      }

      final templateCols =
          await db.rawQuery('PRAGMA table_info(workout_templates)');
      if (!templateCols.any((c) => c['name'] == 'sort_order')) {
        await db.execute(
          'ALTER TABLE workout_templates ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0',
        );
      }

      final sessionCols =
          await db.rawQuery('PRAGMA table_info(workout_sessions)');
      if (!sessionCols.any((c) => c['name'] == 'planned_for')) {
        await db.execute(
          'ALTER TABLE workout_sessions ADD COLUMN planned_for TEXT',
        );
      }

      await _createIndexes(db);
    }
    if (oldVersion < 3) {
      final teCols = await db.rawQuery('PRAGMA table_info(template_exercises)');
      if (!teCols.any((c) => c['name'] == 'target_reps_min')) {
        await db.execute(
          'ALTER TABLE template_exercises ADD COLUMN target_reps_min INTEGER',
        );
      }
      if (!teCols.any((c) => c['name'] == 'target_reps_max')) {
        await db.execute(
          'ALTER TABLE template_exercises ADD COLUMN target_reps_max INTEGER',
        );
      }
    }
    if (oldVersion < 4) {
      // Rebuild workout_sessions so legacy v1 `started_at TEXT NOT NULL` becomes nullable
      // (required for scheduled/planned workouts that have not started yet).
      final cols = await db.rawQuery('PRAGMA table_info(workout_sessions)');
      final startedAtCol =
          cols.where((c) => c['name'] == 'started_at').firstOrNull;
      final isNotNull = startedAtCol != null && startedAtCol['notnull'] == 1;
      if (isNotNull) {
        await db.execute('PRAGMA foreign_keys = OFF');
        await db.execute('''
          CREATE TABLE workout_sessions_new (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            template_id INTEGER REFERENCES workout_templates(id) ON DELETE SET NULL,
            name TEXT NOT NULL,
            planned_for TEXT,
            started_at TEXT,
            finished_at TEXT,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          INSERT INTO workout_sessions_new (id, template_id, name, planned_for, started_at, finished_at, notes)
          SELECT id, template_id, name, planned_for, started_at, finished_at, notes
          FROM workout_sessions
        ''');
        await db.execute('DROP TABLE workout_sessions');
        await db.execute(
          'ALTER TABLE workout_sessions_new RENAME TO workout_sessions',
        );
        await db.execute('PRAGMA foreign_keys = ON');
      }
    }
    if (oldVersion < 5) {
      final setCols = await db.rawQuery('PRAGMA table_info(workout_sets)');
      if (!setCols.any((c) => c['name'] == 'notes')) {
        await db.execute(
          "ALTER TABLE workout_sets ADD COLUMN notes TEXT NOT NULL DEFAULT ''",
        );
      }
    }
    if (oldVersion < 6) {
      final sessionCols =
          await db.rawQuery('PRAGMA table_info(workout_sessions)');
      if (!sessionCols.any((c) => c['name'] == 'location')) {
        await db.execute(
          "ALTER TABLE workout_sessions ADD COLUMN location TEXT NOT NULL DEFAULT ''",
        );
      }
    }
    if (oldVersion < 7) {
      final exCols = await db.rawQuery('PRAGMA table_info(exercises)');
      if (!exCols.any((c) => c['name'] == 'metric_type')) {
        await db.execute(
          "ALTER TABLE exercises ADD COLUMN metric_type TEXT NOT NULL DEFAULT 'strength'",
        );
      }
      final setCols = await db.rawQuery('PRAGMA table_info(workout_sets)');
      if (!setCols.any((c) => c['name'] == 'duration_seconds')) {
        await db.execute(
          'ALTER TABLE workout_sets ADD COLUMN duration_seconds INTEGER',
        );
      }
      if (!setCols.any((c) => c['name'] == 'distance_km')) {
        await db.execute(
          'ALTER TABLE workout_sets ADD COLUMN distance_km REAL',
        );
      }
    }
  }

  static Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_exercise_group_links_group ON exercise_group_links(group_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_template_exercises_template ON template_exercises(template_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_workout_sets_session ON workout_sets(session_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_workout_sets_exercise_date ON workout_sets(exercise_id, performed_at)',
    );
  }
}
