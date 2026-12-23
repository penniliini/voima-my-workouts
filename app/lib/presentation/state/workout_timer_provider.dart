// Manages a versatile countdown timer during active workouts (rest intervals or timed sets).
// Uses wall-clock end timestamps for drift-free countdowns and triggers haptic vibration on finish.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class WorkoutTimerProvider extends ChangeNotifier {
  WorkoutTimerProvider({
    Future<void> Function()? onCompleted,
  }) : _onCompleted = onCompleted ?? _defaultVibrate;

  final Future<void> Function() _onCompleted;

  Timer? _ticker;
  DateTime? _endTime;
  int _remainingSeconds = 0;
  int _lastDurationSeconds = 60;
  bool _isRunning = false;
  int _completedEvents = 0;

  int get remainingSeconds => _remainingSeconds;
  int get lastDurationSeconds => _lastDurationSeconds;
  bool get isRunning => _isRunning;
  bool get isPaused => !_isRunning && _remainingSeconds > 0;
  bool get isActive => _isRunning || _remainingSeconds > 0;
  int get completedEvents => _completedEvents;

  /// Starts a new countdown for [durationSeconds] (> 0).
  void start(int durationSeconds) {
    if (durationSeconds <= 0) return;
    _ticker?.cancel();
    _lastDurationSeconds = durationSeconds;
    _remainingSeconds = durationSeconds;
    _endTime = DateTime.now().add(Duration(seconds: durationSeconds));
    _isRunning = true;
    _startTicker();
    notifyListeners();
  }

  /// Pauses the running countdown while keeping the remaining seconds.
  void pause() {
    if (!_isRunning) return;
    _syncRemaining();
    _ticker?.cancel();
    _endTime = null;
    _isRunning = false;
    notifyListeners();
  }

  /// Resumes a paused countdown.
  void resume() {
    if (_isRunning || _remainingSeconds <= 0) return;
    _endTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
    _isRunning = true;
    _startTicker();
    notifyListeners();
  }

  /// Adds [deltaSeconds] (e.g. +15s) to an active or paused countdown.
  void addSeconds(int deltaSeconds) {
    if (!isActive) return;
    if (_isRunning && _endTime != null) {
      _endTime = _endTime!.add(Duration(seconds: deltaSeconds));
      _syncRemaining();
    } else {
      final updated = _remainingSeconds + deltaSeconds;
      _remainingSeconds = updated < 1 ? 1 : updated;
    }
    notifyListeners();
  }

  /// Restarts the last used duration from the beginning.
  void restart() => start(_lastDurationSeconds);

  /// Stops and clears the countdown back to idle.
  void stop() {
    _ticker?.cancel();
    _ticker = null;
    _endTime = null;
    _remainingSeconds = 0;
    _isRunning = false;
    notifyListeners();
  }

  void _startTicker() {
    _ticker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _onTick(),
    );
  }

  void _onTick() {
    final previous = _remainingSeconds;
    _syncRemaining();
    if (_remainingSeconds <= 0) {
      _ticker?.cancel();
      _ticker = null;
      _endTime = null;
      _remainingSeconds = 0;
      _isRunning = false;
      _completedEvents++;
      notifyListeners();
      unawaited(_onCompleted());
      return;
    }
    if (_remainingSeconds != previous) {
      notifyListeners();
    }
  }

  void _syncRemaining() {
    final end = _endTime;
    if (end == null) return;
    final diffMs = end.difference(DateTime.now()).inMilliseconds;
    _remainingSeconds = diffMs <= 0 ? 0 : (diffMs / 1000).ceil();
  }

  static Future<void> _defaultVibrate() async {
    for (var i = 0; i < 3; i++) {
      await HapticFeedback.vibrate();
      if (i < 2) {
        await Future<void>.delayed(const Duration(milliseconds: 220));
      }
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
