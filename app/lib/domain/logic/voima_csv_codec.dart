// Pure Dart RFC-4180 CSV encoder and decoder for the Voima workout exchange format.
// Supports UTF-8 BOM, comma or semicolon delimiters, Finnish decimal commas, and cardio sets.

import 'package:voima/domain/models/exercise.dart';

/// Single flat row in the Voima CSV format (1 row = 1 performed set).
class VoimaCsvRow {
  const VoimaCsvRow({
    required this.date,
    required this.time,
    required this.workoutName,
    this.location = '',
    required this.exerciseName,
    this.metricType = ExerciseMetricType.strength,
    this.groups = const [],
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    this.durationSeconds,
    this.distanceKm,
    this.restSeconds,
    this.notes = '',
  });

  /// Date formatted as `YYYY-MM-DD`.
  final String date;

  /// Time formatted as `HH:MM` (defaults to `12:00` if omitted on import).
  final String time;
  final String workoutName;
  final String location;
  final String exerciseName;
  final ExerciseMetricType metricType;
  final List<String> groups;
  final int setNumber;
  final int reps;
  final double weightKg;
  final int? durationSeconds;
  final double? distanceKm;
  final int? restSeconds;
  final String notes;

  /// Parses [date] (`YYYY-MM-DD` or `DD.MM.YYYY`) and [time] (`HH:MM`) into a local [DateTime].
  DateTime? toDateTime() {
    final datePart = date.trim();
    int? year;
    int? month;
    int? day;

    if (datePart.contains('-')) {
      final parts = datePart.split('-');
      if (parts.length == 3) {
        year = int.tryParse(parts[0]);
        month = int.tryParse(parts[1]);
        day = int.tryParse(parts[2]);
      }
    } else if (datePart.contains('.')) {
      final parts = datePart.split('.');
      if (parts.length == 3) {
        day = int.tryParse(parts[0]);
        month = int.tryParse(parts[1]);
        year = int.tryParse(parts[2]);
      }
    }

    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    var hour = 12;
    var minute = 0;
    final timeParts = time.trim().split(':');
    if (timeParts.length >= 2) {
      hour = int.tryParse(timeParts[0]) ?? 12;
      minute = int.tryParse(timeParts[1]) ?? 0;
    }

    return DateTime(year, month, day, hour, minute);
  }
}

class VoimaCsvParseResult {
  const VoimaCsvParseResult({
    required this.rows,
    required this.skippedCount,
  });

  final List<VoimaCsvRow> rows;
  final int skippedCount;
}

/// Single flat row in the Voima Programs CSV format (1 row = 1 exercise slot in a template).
class VoimaProgramCsvRow {
  const VoimaProgramCsvRow({
    required this.programName,
    this.programNotes = '',
    required this.exerciseOrder,
    required this.exerciseName,
    this.metricType = ExerciseMetricType.strength,
    this.groups = const [],
    this.targetSets = 3,
    this.targetRepsMin,
    this.targetRepsMax,
    this.restSeconds,
    this.exerciseNotes = '',
  });

  final String programName;
  final String programNotes;
  final int exerciseOrder;
  final String exerciseName;
  final ExerciseMetricType metricType;
  final List<String> groups;
  final int targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int? restSeconds;
  final String exerciseNotes;
}

class VoimaProgramCsvParseResult {
  const VoimaProgramCsvParseResult({
    required this.rows,
    required this.skippedCount,
  });

  final List<VoimaProgramCsvRow> rows;
  final int skippedCount;
}

class VoimaCsvCodec {
  VoimaCsvCodec._();

  static const List<String> headers = [
    'date',
    'time',
    'workout_name',
    'location',
    'exercise',
    'metric_type',
    'groups',
    'set_number',
    'reps',
    'weight_kg',
    'duration_seconds',
    'distance_km',
    'rest_seconds',
    'notes',
  ];

  /// Encodes [rows] as UTF-8 CSV with BOM so Excel renders Finnish characters cleanly.
  static String encode(List<VoimaCsvRow> rows) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(headers.join(','));

    for (final row in rows) {
      final weightStr = row.weightKg == row.weightKg.truncateToDouble()
          ? row.weightKg.toInt().toString()
          : row.weightKg.toStringAsFixed(1);
      final distanceStr = row.distanceKm == null
          ? ''
          : (row.distanceKm == row.distanceKm!.truncateToDouble()
              ? row.distanceKm!.toInt().toString()
              : row.distanceKm!.toStringAsFixed(2));
      final fields = [
        row.date,
        row.time,
        row.workoutName,
        row.location,
        row.exerciseName,
        row.metricType.dbValue,
        row.groups.join(' | '),
        row.setNumber.toString(),
        row.reps.toString(),
        weightStr,
        row.durationSeconds?.toString() ?? '',
        distanceStr,
        row.restSeconds?.toString() ?? '',
        row.notes,
      ];
      buffer.writeln(fields.map(_escapeField).join(','));
    }

    return buffer.toString();
  }

  /// Decodes a Voima CSV string into validated [VoimaCsvRow]s.
  static VoimaCsvParseResult decode(String rawContent) {
    final cleaned = rawContent.startsWith('\uFEFF')
        ? rawContent.substring(1)
        : rawContent;
    final lines = _splitCsvLines(cleaned);
    if (lines.isEmpty) {
      return const VoimaCsvParseResult(rows: [], skippedCount: 0);
    }

    final delimiter = _detectDelimiter(lines.first);
    final headerCells = _parseLine(lines.first, delimiter)
        .map((c) => c.trim().toLowerCase())
        .toList();

    final colIndex = <String, int>{};
    for (var i = 0; i < headerCells.length; i++) {
      colIndex[headerCells[i]] = i;
    }

    // Require core columns: date, exercise, reps.
    if (!colIndex.containsKey('date') ||
        !colIndex.containsKey('exercise') ||
        !colIndex.containsKey('reps')) {
      throw const FormatException('Missing required Voima CSV headers.');
    }

    final rows = <VoimaCsvRow>[];
    var skipped = 0;

    for (var lineIdx = 1; lineIdx < lines.length; lineIdx++) {
      final line = lines[lineIdx];
      if (line.trim().isEmpty) continue;
      final cells = _parseLine(line, delimiter);

      String cell(String key) {
        final idx = colIndex[key];
        if (idx == null || idx >= cells.length) return '';
        return cells[idx].trim();
      }

      final date = cell('date');
      final time = cell('time').isEmpty ? '12:00' : cell('time');
      final workoutName =
          cell('workout_name').isEmpty ? 'Imported Workout' : cell('workout_name');
      final exercise = cell('exercise');
      final reps = int.tryParse(cell('reps')) ?? 0;
      final weightRaw = cell('weight_kg').replaceAll(',', '.');
      final weight = weightRaw.isEmpty ? 0.0 : double.tryParse(weightRaw);
      final durationRaw = cell('duration_seconds');
      final durationSeconds =
          durationRaw.isEmpty ? null : int.tryParse(durationRaw);
      final distanceRaw = cell('distance_km').replaceAll(',', '.');
      final distanceKm =
          distanceRaw.isEmpty ? null : double.tryParse(distanceRaw);

      final hasStrength = reps > 0 && weight != null && weight >= 0;
      final hasCardio = durationSeconds != null &&
          durationSeconds > 0 &&
          (distanceKm == null || distanceKm >= 0);

      if (date.isEmpty || exercise.isEmpty || (!hasStrength && !hasCardio)) {
        skipped++;
        continue;
      }

      final metricRaw = cell('metric_type');
      final metricType = metricRaw.isNotEmpty
          ? ExerciseMetricType.fromDb(metricRaw)
          : (hasCardio && !hasStrength
              ? ExerciseMetricType.cardio
              : ExerciseMetricType.strength);

      final groupsRaw = cell('groups');
      final groups = groupsRaw.isEmpty
          ? const <String>[]
          : groupsRaw
              .split(RegExp(r'[|;]'))
              .map((g) => g.trim())
              .where((g) => g.isNotEmpty)
              .toList();

      final setNumber = int.tryParse(cell('set_number')) ?? 1;
      final restRaw = cell('rest_seconds');
      final restSeconds = restRaw.isEmpty ? null : int.tryParse(restRaw);
      final notes = cell('notes');
      final locationRaw = cell('location');

      final candidate = VoimaCsvRow(
        date: date,
        time: time,
        workoutName: workoutName,
        location: locationRaw.length > 60
            ? locationRaw.substring(0, 60)
            : locationRaw,
        exerciseName: exercise,
        metricType: metricType,
        groups: groups,
        setNumber: setNumber > 0 ? setNumber : 1,
        reps: reps,
        weightKg: weight ?? 0.0,
        durationSeconds: durationSeconds,
        distanceKm: distanceKm,
        restSeconds: restSeconds,
        notes: notes.length > 120 ? notes.substring(0, 120) : notes,
      );

      if (candidate.toDateTime() == null) {
        skipped++;
        continue;
      }

      rows.add(candidate);
    }

    return VoimaCsvParseResult(rows: rows, skippedCount: skipped);
  }

  static const List<String> programHeaders = [
    'program_name',
    'program_notes',
    'exercise_order',
    'exercise',
    'metric_type',
    'groups',
    'target_sets',
    'target_reps_min',
    'target_reps_max',
    'rest_seconds',
    'exercise_notes',
  ];

  /// Returns true when the CSV header identifies a Voima Programs file (`program_name`).
  static bool isProgramsCsv(String rawContent) {
    final cleaned = rawContent.startsWith('\uFEFF')
        ? rawContent.substring(1)
        : rawContent;
    final lines = _splitCsvLines(cleaned);
    if (lines.isEmpty) return false;
    final delimiter = _detectDelimiter(lines.first);
    final headerCells = _parseLine(lines.first, delimiter)
        .map((c) => c.trim().toLowerCase())
        .toList();
    return headerCells.contains('program_name');
  }

  /// Encodes workout program rows as UTF-8 CSV with BOM for Excel compatibility.
  static String encodePrograms(List<VoimaProgramCsvRow> rows) {
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(programHeaders.join(','));

    for (final row in rows) {
      final fields = [
        row.programName,
        row.programNotes,
        row.exerciseOrder.toString(),
        row.exerciseName,
        row.metricType.dbValue,
        row.groups.join(' | '),
        row.targetSets.toString(),
        row.targetRepsMin?.toString() ?? '',
        row.targetRepsMax?.toString() ?? '',
        row.restSeconds?.toString() ?? '',
        row.exerciseNotes,
      ];
      buffer.writeln(fields.map(_escapeField).join(','));
    }

    return buffer.toString();
  }

  /// Decodes a Voima Programs CSV string into validated [VoimaProgramCsvRow]s.
  static VoimaProgramCsvParseResult decodePrograms(String rawContent) {
    final cleaned = rawContent.startsWith('\uFEFF')
        ? rawContent.substring(1)
        : rawContent;
    final lines = _splitCsvLines(cleaned);
    if (lines.isEmpty) {
      return const VoimaProgramCsvParseResult(rows: [], skippedCount: 0);
    }

    final delimiter = _detectDelimiter(lines.first);
    final headerCells = _parseLine(lines.first, delimiter)
        .map((c) => c.trim().toLowerCase())
        .toList();

    final colIndex = <String, int>{};
    for (var i = 0; i < headerCells.length; i++) {
      colIndex[headerCells[i]] = i;
    }

    if (!colIndex.containsKey('program_name') ||
        !colIndex.containsKey('exercise')) {
      throw const FormatException('Missing required Voima Programs CSV headers.');
    }

    final rows = <VoimaProgramCsvRow>[];
    var skipped = 0;

    for (var lineIdx = 1; lineIdx < lines.length; lineIdx++) {
      final line = lines[lineIdx];
      if (line.trim().isEmpty) continue;
      final cells = _parseLine(line, delimiter);

      String cell(String key) {
        final idx = colIndex[key];
        if (idx == null || idx >= cells.length) return '';
        return cells[idx].trim();
      }

      final programName = cell('program_name');
      final exercise = cell('exercise');
      if (programName.isEmpty || exercise.isEmpty) {
        skipped++;
        continue;
      }

      final order = int.tryParse(cell('exercise_order')) ?? (rows.length + 1);
      final targetSetsRaw = int.tryParse(cell('target_sets')) ?? 3;
      final targetSets = targetSetsRaw > 0 ? targetSetsRaw : 3;
      final minRepsRaw = cell('target_reps_min');
      final maxRepsRaw = cell('target_reps_max');
      final targetRepsMin =
          minRepsRaw.isEmpty ? null : int.tryParse(minRepsRaw);
      final targetRepsMax =
          maxRepsRaw.isEmpty ? null : int.tryParse(maxRepsRaw);
      final restRaw = cell('rest_seconds');
      final restSeconds = restRaw.isEmpty ? null : int.tryParse(restRaw);

      final groupsRaw = cell('groups');
      final groups = groupsRaw.isEmpty
          ? const <String>[]
          : groupsRaw
              .split(RegExp(r'[|;]'))
              .map((g) => g.trim())
              .where((g) => g.isNotEmpty)
              .toList();

      rows.add(
        VoimaProgramCsvRow(
          programName: programName,
          programNotes: cell('program_notes'),
          exerciseOrder: order,
          exerciseName: exercise,
          metricType: ExerciseMetricType.fromDb(cell('metric_type')),
          groups: groups,
          targetSets: targetSets,
          targetRepsMin: targetRepsMin,
          targetRepsMax: targetRepsMax,
          restSeconds: restSeconds,
          exerciseNotes: cell('exercise_notes'),
        ),
      );
    }

    return VoimaProgramCsvParseResult(rows: rows, skippedCount: skipped);
  }

  static String _escapeField(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String _detectDelimiter(String headerLine) {
    final commas = ','.allMatches(headerLine).length;
    final semicolons = ';'.allMatches(headerLine).length;
    return semicolons > commas ? ';' : ',';
  }

  static List<String> _splitCsvLines(String content) {
    final lines = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < content.length; i++) {
      final ch = content[i];
      if (ch == '"') {
        inQuotes = !inQuotes;
        current.write(ch);
      } else if (!inQuotes && (ch == '\n' || ch == '\r')) {
        if (ch == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
          i++;
        }
        lines.add(current.toString());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    if (current.isNotEmpty) {
      lines.add(current.toString());
    }
    return lines;
  }

  static List<String> _parseLine(String line, String delimiter) {
    final fields = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final ch = line[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < line.length && line[i + 1] == '"') {
            current.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          current.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == delimiter) {
          fields.add(current.toString());
          current.clear();
        } else {
          current.write(ch);
        }
      }
    }
    fields.add(current.toString());
    return fields;
  }
}
