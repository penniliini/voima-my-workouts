// Manages reactive state for workout templates, drag-and-drop ordering,
// planned sessions, and completed workout history (including past-session edits).

import 'package:flutter/foundation.dart';
import 'package:voima/domain/logic/workout_formatters.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_set.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

class WorkoutProvider extends ChangeNotifier {
  WorkoutProvider({
    required WorkoutRepository workoutRepository,
  }) : _workoutRepo = workoutRepository;

  final WorkoutRepository _workoutRepo;

  List<WorkoutTemplate> _templates = const [];
  Map<int, List<TemplateExercise>> _templateExercisesById = const {};
  List<WorkoutSession> _plannedSessions = const [];
  List<WorkoutSession> _completedSessions = const [];
  List<String> _locations = const [];
  WorkoutSession? _latestCompletedSession;
  bool _isLoading = false;

  List<WorkoutTemplate> get templates => _templates;
  List<WorkoutSession> get plannedSessions => _plannedSessions;
  List<WorkoutSession> get completedSessions => _completedSessions;
  List<String> get locations => _locations;
  WorkoutSession? get latestCompletedSession => _latestCompletedSession;
  bool get isLoading => _isLoading;

  List<TemplateExercise> exercisesForTemplate(int templateId) {
    return _templateExercisesById[templateId] ?? const [];
  }

  /// Filters completed sessions by [query] across name, location, and date.
  List<WorkoutSession> filterCompletedSessions(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return _completedSessions;
    return _completedSessions.where((s) {
      if (s.name.toLowerCase().contains(normalized)) return true;
      if (s.location.toLowerCase().contains(normalized)) return true;
      final dt = s.startedAt?.toLocal();
      if (dt != null) {
        final formatted = WorkoutFormatters.formatDate(dt).toLowerCase();
        final iso =
            '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        if (formatted.contains(normalized) || iso.contains(normalized)) {
          return true;
        }
      }
      return false;
    }).toList();
  }

  WorkoutSession? completedSessionById(int sessionId) {
    for (final s in _completedSessions) {
      if (s.id == sessionId) return s;
    }
    return null;
  }

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _templates = await _workoutRepo.getAllTemplates();
    final map = <int, List<TemplateExercise>>{};
    for (final template in _templates) {
      final id = template.id;
      if (id != null) {
        map[id] = await _workoutRepo.getTemplateExercises(id);
      }
    }
    _templateExercisesById = map;
    _plannedSessions = await _workoutRepo.getPlannedSessions();
    _completedSessions = await _workoutRepo.getCompletedSessions();
    _locations = await _workoutRepo.getDistinctLocations();
    _latestCompletedSession =
        _completedSessions.isNotEmpty ? _completedSessions.first : null;

    _isLoading = false;
    notifyListeners();
  }

  Future<WorkoutTemplate> saveTemplate({
    WorkoutTemplate? existing,
    required String name,
    String notes = '',
    required List<TemplateExercise> exercises,
  }) async {
    final template = existing != null
        ? existing.copyWith(name: name.trim(), notes: notes.trim())
        : WorkoutTemplate(
            name: name.trim(),
            notes: notes.trim(),
            createdAt: DateTime.now(),
          );
    final saved = await _workoutRepo.saveTemplate(template, exercises);
    await loadAll();
    return saved;
  }

  Future<void> deleteTemplate(int templateId) async {
    await _workoutRepo.deleteTemplate(templateId);
    await loadAll();
  }

  Future<WorkoutSession> scheduleWorkout({
    required WorkoutTemplate template,
    required DateTime plannedFor,
    String location = '',
  }) async {
    final trimmedLocation = location.trim();
    final created = await _workoutRepo.createSession(
      WorkoutSession(
        templateId: template.id,
        name: template.name,
        location: trimmedLocation.length > WorkoutSession.maxLocationLength
            ? trimmedLocation.substring(0, WorkoutSession.maxLocationLength)
            : trimmedLocation,
        plannedFor: plannedFor,
      ),
    );
    await loadAll();
    return created;
  }

  Future<void> deleteScheduledWorkout(int sessionId) async {
    await _workoutRepo.deleteSession(sessionId);
    await loadAll();
  }

  /// Reorders templates optimistically in memory and persists new `sort_order`.
  ///
  /// Expects [newIndex] already adjusted for removal (matches `onReorderItem`).
  Future<void> reorderTemplates(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 ||
        oldIndex >= _templates.length ||
        newIndex < 0 ||
        newIndex >= _templates.length) {
      return;
    }

    final updated = List<WorkoutTemplate>.of(_templates);
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    _templates = [
      for (var i = 0; i < updated.length; i++)
        updated[i].copyWith(sortOrder: i),
    ];
    notifyListeners();

    final orderedIds = _templates.map((t) => t.id!).toList();
    await _workoutRepo.reorderTemplates(orderedIds);
  }

  Future<List<WorkoutSet>> getSetsForSession(int sessionId) {
    return _workoutRepo.getSetsForSession(sessionId);
  }

  /// Updates a past session's start timestamp (must not be in the future).
  /// Preserves original duration if finishedAt exists, clamped to `now`.
  Future<bool> updateSessionStartTime(
    WorkoutSession session,
    DateTime newStartedAt,
  ) async {
    final now = DateTime.now();
    if (newStartedAt.isAfter(now)) return false;

    DateTime? newFinishedAt = session.finishedAt;
    if (session.startedAt != null && session.finishedAt != null) {
      final originalDuration =
          session.finishedAt!.difference(session.startedAt!);
      final shiftedEnd = newStartedAt.add(
        originalDuration.isNegative ? Duration.zero : originalDuration,
      );
      newFinishedAt = shiftedEnd.isAfter(now) ? now : shiftedEnd;
    }

    await _workoutRepo.updateSession(
      session.copyWith(startedAt: newStartedAt, finishedAt: newFinishedAt),
    );
    await loadAll();
    return true;
  }

  Future<void> updateSessionLocation(
    WorkoutSession session,
    String location,
  ) async {
    final trimmed = location.trim();
    final safeLocation = trimmed.length > WorkoutSession.maxLocationLength
        ? trimmed.substring(0, WorkoutSession.maxLocationLength)
        : trimmed;
    await _workoutRepo.updateSession(session.copyWith(location: safeLocation));
    await loadAll();
  }

  Future<void> updateSessionName(
    WorkoutSession session,
    String name,
  ) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _workoutRepo.updateSession(session.copyWith(name: trimmed));
    await loadAll();
  }

  /// Creates a new reusable [WorkoutTemplate] from a completed session's logged sets.
  /// Preserves exercise order, circuit repeats, and performed set counts.
  Future<WorkoutTemplate?> saveSessionAsTemplate({
    required String name,
    required List<WorkoutSet> sets,
    String notes = '',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || sets.isEmpty) return null;

    final grouped = <({int order, int exerciseId}), int>{};
    for (final s in sets) {
      final key = (order: s.exerciseOrder, exerciseId: s.exerciseId);
      grouped[key] = (grouped[key] ?? 0) + 1;
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => a.key.order.compareTo(b.key.order));

    final templateExercises = [
      for (var i = 0; i < entries.length; i++)
        TemplateExercise(
          templateId: 0,
          exerciseId: entries[i].key.exerciseId,
          sortOrder: i,
          targetSets: entries[i].value,
        ),
    ];

    return saveTemplate(
      name: trimmed,
      notes: notes,
      exercises: templateExercises,
    );
  }

  Future<void> updateLoggedSet(WorkoutSet updatedSet) async {
    await _workoutRepo.updateSet(updatedSet);
    notifyListeners();
  }

  Future<WorkoutSet> addLoggedSet(WorkoutSet newSet) async {
    final saved = await _workoutRepo.addSet(newSet);
    notifyListeners();
    return saved;
  }

  Future<void> deleteLoggedSet(int setId) async {
    await _workoutRepo.deleteSet(setId);
    notifyListeners();
  }

  Future<void> deleteCompletedSession(int sessionId) async {
    await _workoutRepo.deleteSession(sessionId);
    await loadAll();
  }
}
