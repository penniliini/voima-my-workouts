// Handles exporting and importing both completed workouts and workout programs (templates)
// in Excel-compatible Voima CSV format with automatic group/exercise creation and duplicate guards.

import 'package:voima/domain/logic/voima_csv_codec.dart';
import 'package:voima/domain/models/exercise.dart';
import 'package:voima/domain/models/exercise_group.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/domain/repositories/exercise_repository.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

class ImportSummary {
  const ImportSummary({
    required this.sessionsImported,
    required this.setsImported,
    required this.rowsSkipped,
  });

  final int sessionsImported;
  final int setsImported;
  final int rowsSkipped;
}

class ProgramImportSummary {
  const ProgramImportSummary({
    required this.programsImported,
    required this.exercisesLinked,
    required this.rowsSkipped,
  });

  final int programsImported;
  final int exercisesLinked;
  final int rowsSkipped;
}

class CsvImportResult {
  const CsvImportResult({
    this.workoutSummary,
    this.programSummary,
  });

  final ImportSummary? workoutSummary;
  final ProgramImportSummary? programSummary;

  bool get isPrograms => programSummary != null;
}

class WorkoutTransferService {
  WorkoutTransferService({
    required ExerciseRepository exerciseRepository,
    required WorkoutRepository workoutRepository,
  })  : _exerciseRepo = exerciseRepository,
        _workoutRepo = workoutRepository;

  final ExerciseRepository _exerciseRepo;
  final WorkoutRepository _workoutRepo;

  /// Exports all completed workouts and their sets into a Voima CSV string.
  /// Returns null if there are no completed workouts yet.
  Future<String?> exportCompletedToCsv() async {
    final sessions = await _workoutRepo.getCompletedSessions();
    if (sessions.isEmpty) return null;

    final groups = await _exerciseRepo.getAllGroups();
    final groupNameById = {
      for (final g in groups)
        if (g.id != null) g.id!: g.name,
    };

    final exercises = await _exerciseRepo.getAllExercises();
    final exerciseById = {
      for (final e in exercises)
        if (e.id != null) e.id!: e,
    };

    final rows = <VoimaCsvRow>[];
    for (final session in sessions.reversed) {
      final sets = await _workoutRepo.getSetsForSession(session.id!);
      final sessionTime =
          (session.startedAt ?? session.finishedAt ?? DateTime.now()).toLocal();
      final dateStr =
          '${sessionTime.year.toString().padLeft(4, '0')}-${sessionTime.month.toString().padLeft(2, '0')}-${sessionTime.day.toString().padLeft(2, '0')}';
      final timeStr =
          '${sessionTime.hour.toString().padLeft(2, '0')}:${sessionTime.minute.toString().padLeft(2, '0')}';

      for (final s in sets) {
        final exercise = exerciseById[s.exerciseId];
        final exerciseGroups = exercise != null
            ? exercise.groupIds
                .map((id) => groupNameById[id])
                .whereType<String>()
                .toList()
            : const <String>[];

        rows.add(
          VoimaCsvRow(
            date: dateStr,
            time: timeStr,
            workoutName: session.name,
            location: session.location,
            exerciseName: exercise?.name ?? 'Exercise #${s.exerciseId}',
            metricType: exercise?.metricType ?? ExerciseMetricType.strength,
            groups: exerciseGroups,
            setNumber: s.setNumber,
            reps: s.reps,
            weightKg: s.weightKg,
            durationSeconds: s.durationSeconds,
            distanceKm: s.distanceKm,
            restSeconds: exercise?.restSeconds,
            notes: s.notes,
          ),
        );
      }
    }

    return VoimaCsvCodec.encode(rows);
  }

  /// Imports workouts from a Voima CSV string into SQLite.
  Future<ImportSummary> importFromCsv(String csvContent) async {
    final parsed = VoimaCsvCodec.decode(csvContent);
    var skipped = parsed.skippedCount;
    if (parsed.rows.isEmpty) {
      return ImportSummary(
        sessionsImported: 0,
        setsImported: 0,
        rowsSkipped: skipped,
      );
    }

    // Build case-insensitive lookup maps for existing groups and exercises.
    final existingGroups = await _exerciseRepo.getAllGroups();
    final groupByName = <String, ExerciseGroup>{
      for (final g in existingGroups) g.name.trim().toLowerCase(): g,
    };

    final existingExercises = await _exerciseRepo.getAllExercises();
    final exerciseByName = <String, Exercise>{
      for (final e in existingExercises) e.name.trim().toLowerCase(): e,
    };

    // Duplicate session guard keyed by `date|time|name`.
    final existingSessions = await _workoutRepo.getCompletedSessions();
    final existingSessionKeys = <String>{};
    for (final s in existingSessions) {
      final dt = (s.startedAt ?? s.finishedAt)?.toLocal();
      if (dt != null) {
        existingSessionKeys.add(_sessionKey(dt, s.name));
      }
    }

    // Group incoming CSV rows into sessions.
    final groupedRows = <String, List<VoimaCsvRow>>{};
    final sessionDates = <String, DateTime>{};
    final sessionNames = <String, String>{};
    final sessionLocations = <String, String>{};

    for (final row in parsed.rows) {
      final dt = row.toDateTime()!;
      final key = _sessionKey(dt, row.workoutName);
      if (existingSessionKeys.contains(key)) {
        skipped++;
        continue;
      }
      (groupedRows[key] ??= []).add(row);
      sessionDates[key] = dt;
      sessionNames[key] = row.workoutName;
      if (row.location.isNotEmpty && !sessionLocations.containsKey(key)) {
        sessionLocations[key] = row.location;
      }
    }

    var sessionsImported = 0;
    var setsImported = 0;

    for (final entry in groupedRows.entries) {
      final key = entry.key;
      final sessionRows = entry.value;
      final startedAt = sessionDates[key]!;
      final finishedAt = startedAt.add(const Duration(minutes: 45));

      final session = await _workoutRepo.createSession(
        WorkoutSession(
          name: sessionNames[key]!,
          location: sessionLocations[key] ?? '',
          startedAt: startedAt,
          finishedAt: finishedAt,
        ),
      );
      sessionsImported++;

      final exerciseOrderMap = <int, int>{};
      for (final row in sessionRows) {
        final groupIds = <int>[];
        for (final groupName in row.groups) {
          final norm = groupName.trim().toLowerCase();
          var group = groupByName[norm];
          if (group == null) {
            group = await _exerciseRepo.createGroup(
              ExerciseGroup(name: groupName.trim(), createdAt: startedAt),
            );
            groupByName[norm] = group;
          }
          groupIds.add(group.id!);
        }

        final exNorm = row.exerciseName.trim().toLowerCase();
        var exercise = exerciseByName[exNorm];
        if (exercise == null) {
          exercise = await _exerciseRepo.createExercise(
            Exercise(
              name: row.exerciseName.trim(),
              groupIds: groupIds,
              metricType: row.metricType,
              restSeconds: row.restSeconds,
              createdAt: startedAt,
            ),
          );
          exerciseByName[exNorm] = exercise;
        }

        final exOrder = exerciseOrderMap.putIfAbsent(
          exercise.id!,
          () => exerciseOrderMap.length,
        );

        await _workoutRepo.addSet(
          WorkoutSet(
            sessionId: session.id!,
            exerciseId: exercise.id!,
            exerciseOrder: exOrder,
            setNumber: row.setNumber,
            reps: row.reps,
            weightKg: row.weightKg,
            durationSeconds: row.durationSeconds,
            distanceKm: row.distanceKm,
            performedAt: startedAt,
            notes: row.notes,
          ),
        );
        setsImported++;
      }
    }

    return ImportSummary(
      sessionsImported: sessionsImported,
      setsImported: setsImported,
      rowsSkipped: skipped,
    );
  }

  /// Exports all saved workout templates (programs) into a Voima Programs CSV string.
  /// Returns null if there are no templates yet.
  Future<String?> exportProgramsToCsv() async {
    final templates = await _workoutRepo.getAllTemplates();
    if (templates.isEmpty) return null;

    final groups = await _exerciseRepo.getAllGroups();
    final groupNameById = {
      for (final g in groups)
        if (g.id != null) g.id!: g.name,
    };

    final exercises = await _exerciseRepo.getAllExercises();
    final exerciseById = {
      for (final e in exercises)
        if (e.id != null) e.id!: e,
    };

    final rows = <VoimaProgramCsvRow>[];
    for (final template in templates) {
      final items = await _workoutRepo.getTemplateExercises(template.id!);
      for (var i = 0; i < items.length; i++) {
        final item = items[i];
        final exercise = exerciseById[item.exerciseId];
        final exerciseGroups = exercise != null
            ? exercise.groupIds
                .map((id) => groupNameById[id])
                .whereType<String>()
                .toList()
            : const <String>[];

        rows.add(
          VoimaProgramCsvRow(
            programName: template.name,
            programNotes: template.notes,
            exerciseOrder: i + 1,
            exerciseName: exercise?.name ?? 'Exercise #${item.exerciseId}',
            metricType: exercise?.metricType ?? ExerciseMetricType.strength,
            groups: exerciseGroups,
            targetSets: item.targetSets,
            targetRepsMin: item.targetRepsMin,
            targetRepsMax: item.targetRepsMax,
            restSeconds: exercise?.restSeconds,
            exerciseNotes: exercise?.notes ?? '',
          ),
        );
      }
    }

    if (rows.isEmpty) return null;
    return VoimaCsvCodec.encodePrograms(rows);
  }

  /// Imports workout templates from a Voima Programs CSV string into SQLite.
  Future<ProgramImportSummary> importProgramsFromCsv(String csvContent) async {
    final parsed = VoimaCsvCodec.decodePrograms(csvContent);
    var skipped = parsed.skippedCount;
    if (parsed.rows.isEmpty) {
      return ProgramImportSummary(
        programsImported: 0,
        exercisesLinked: 0,
        rowsSkipped: skipped,
      );
    }

    final existingGroups = await _exerciseRepo.getAllGroups();
    final groupByName = <String, ExerciseGroup>{
      for (final g in existingGroups) g.name.trim().toLowerCase(): g,
    };

    final existingExercises = await _exerciseRepo.getAllExercises();
    final exerciseByName = <String, Exercise>{
      for (final e in existingExercises) e.name.trim().toLowerCase(): e,
    };

    final existingTemplates = await _workoutRepo.getAllTemplates();
    final existingTemplateNames = existingTemplates
        .map((t) => t.name.trim().toLowerCase())
        .toSet();

    final grouped = <String, List<VoimaProgramCsvRow>>{};
    final displayNameByKey = <String, String>{};
    final notesByKey = <String, String>{};

    for (final row in parsed.rows) {
      final key = row.programName.trim().toLowerCase();
      if (existingTemplateNames.contains(key)) {
        skipped++;
        continue;
      }
      (grouped[key] ??= []).add(row);
      displayNameByKey.putIfAbsent(key, () => row.programName.trim());
      if (row.programNotes.isNotEmpty && !notesByKey.containsKey(key)) {
        notesByKey[key] = row.programNotes;
      }
    }

    final now = DateTime.now();
    var programsImported = 0;
    var exercisesLinked = 0;

    for (final entry in grouped.entries) {
      final key = entry.key;
      final programRows = List<VoimaProgramCsvRow>.of(entry.value)
        ..sort((a, b) => a.exerciseOrder.compareTo(b.exerciseOrder));

      final templateItems = <TemplateExercise>[];
      for (var i = 0; i < programRows.length; i++) {
        final row = programRows[i];
        final groupIds = <int>[];
        for (final groupName in row.groups) {
          final norm = groupName.trim().toLowerCase();
          var group = groupByName[norm];
          if (group == null) {
            group = await _exerciseRepo.createGroup(
              ExerciseGroup(name: groupName.trim(), createdAt: now),
            );
            groupByName[norm] = group;
          }
          groupIds.add(group.id!);
        }

        final exNorm = row.exerciseName.trim().toLowerCase();
        var exercise = exerciseByName[exNorm];
        if (exercise == null) {
          exercise = await _exerciseRepo.createExercise(
            Exercise(
              name: row.exerciseName.trim(),
              groupIds: groupIds,
              metricType: row.metricType,
              restSeconds: row.restSeconds,
              notes: row.exerciseNotes,
              createdAt: now,
            ),
          );
          exerciseByName[exNorm] = exercise;
        }

        templateItems.add(
          TemplateExercise(
            templateId: 0,
            exerciseId: exercise.id!,
            sortOrder: i,
            targetSets: row.targetSets,
            targetRepsMin: row.targetRepsMin,
            targetRepsMax: row.targetRepsMax,
          ),
        );
        exercisesLinked++;
      }

      await _workoutRepo.saveTemplate(
        WorkoutTemplate(
          name: displayNameByKey[key]!,
          notes: notesByKey[key] ?? '',
          createdAt: now,
        ),
        templateItems,
      );
      programsImported++;
    }

    return ProgramImportSummary(
      programsImported: programsImported,
      exercisesLinked: exercisesLinked,
      rowsSkipped: skipped,
    );
  }

  /// Auto-detects whether [csvContent] contains Workout Programs or Workout History.
  Future<CsvImportResult> importAutoCsv(String csvContent) async {
    if (VoimaCsvCodec.isProgramsCsv(csvContent)) {
      final summary = await importProgramsFromCsv(csvContent);
      return CsvImportResult(programSummary: summary);
    }
    final summary = await importFromCsv(csvContent);
    return CsvImportResult(workoutSummary: summary);
  }

  String _sessionKey(DateTime dt, String name) {
    final date =
        '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$date|$time|${name.trim().toLowerCase()}';
  }
}
