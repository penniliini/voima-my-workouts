import 'package:flutter_test/flutter_test.dart';
import 'package:voima/presentation/state/workout_timer_provider.dart';

void main() {
  group('WorkoutTimerProvider', () {
    test('starts, pauses, adds time, resumes, and stops cleanly', () {
      var completedCalls = 0;
      final timer = WorkoutTimerProvider(
        onCompleted: () async => completedCalls++,
      );
      addTearDown(timer.dispose);

      expect(timer.isActive, isFalse);
      expect(timer.remainingSeconds, 0);

      timer.start(90);
      expect(timer.isRunning, isTrue);
      expect(timer.isActive, isTrue);
      expect(timer.remainingSeconds, 90);
      expect(timer.lastDurationSeconds, 90);

      timer.pause();
      expect(timer.isRunning, isFalse);
      expect(timer.isPaused, isTrue);
      final pausedAt = timer.remainingSeconds;

      timer.addSeconds(15);
      expect(timer.remainingSeconds, pausedAt + 15);

      timer.resume();
      expect(timer.isRunning, isTrue);

      timer.stop();
      expect(timer.isActive, isFalse);
      expect(timer.remainingSeconds, 0);
      expect(completedCalls, 0);
    });

    test('triggers onCompleted and increments completedEvents when countdown finishes',
        () async {
      var completedCalls = 0;
      final timer = WorkoutTimerProvider(
        onCompleted: () async => completedCalls++,
      );
      addTearDown(timer.dispose);

      timer.start(1);
      await Future<void>.delayed(const Duration(milliseconds: 1350));

      expect(timer.isRunning, isFalse);
      expect(timer.isActive, isFalse);
      expect(timer.remainingSeconds, 0);
      expect(timer.completedEvents, 1);
      expect(completedCalls, 1);
    });
  });
}
