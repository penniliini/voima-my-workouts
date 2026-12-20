// Manages reactive state for workout templates, drag-and-drop ordering,
// and planned/latest workout session summaries.

import 'package:flutter/foundation.dart';
import 'package:voima/domain/models/template_exercise.dart';
import 'package:voima/domain/models/workout_session.dart';
import 'package:voima/domain/models/workout_template.dart';
import 'package:voima/domain/repositories/workout_repository.dart';

/// Reactive state holder for workout templates and session summaries.
class WorkoutProvider extends ChangeNotifier {
  WorkoutProvider({
    required WorkoutRepository workoutRepository,
  }) : _workoutRepo = workoutRepository;

  final WorkoutRepository _workoutRepo;

  List<WorkoutTemplate> _templates = const [];
  Map<int, List<TemplateExercise>> _templateExercisesById = const {};
  List<WorkoutSession> _plannedSessions = const [];
  WorkoutSession? _latestCompletedSession;
  bool _isLoading = false;

  List<WorkoutTemplate> get templates => _templates;
  List<WorkoutSession> get plannedSessions => _plannedSessions;
  WorkoutSession? get latestCompletedSession => _latestCompletedSession;
  bool get isLoading => _isLoading;

  List<TemplateExercise> exercisesForTemplate(int templateId) {
    return _templateExercisesById[templateId] ?? const [];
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
    _latestCompletedSession = await _workoutRepo.getLatestCompletedSession();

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
  }) async {
    final created = await _workoutRepo.createSession(
      WorkoutSession(
        templateId: template.id,
        name: template.name,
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
}
