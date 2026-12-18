import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/daily_routines/logic/routine_day_progress.dart';
import 'package:grad_project/features/daily_routines/logic/routine_step_clock.dart';

List<StepClockEvent> tickTimes(RoutineStepClock clock, int seconds) =>
    [for (var i = 0; i < seconds; i++) clock.tick()];

void main() {
  group('RoutineStepClock (8.4)', () {
    test('counts down and asks when the time ends', () {
      final clock = RoutineStepClock(3);
      expect(tickTimes(clock, 2), everyElement(StepClockEvent.none));
      expect(clock.remainingSeconds, 1);
      expect(clock.tick(), StepClockEvent.askForMoreTime);
      expect(clock.isAsking, isTrue);
    });

    test('asks once more after 15 seconds, then moves on after 15 more', () {
      final clock = RoutineStepClock(1)..tick();
      expect(tickTimes(clock, 14), everyElement(StepClockEvent.none));
      expect(clock.tick(), StepClockEvent.askForMoreTime);
      expect(tickTimes(clock, 14), everyElement(StepClockEvent.none));
      expect(clock.tick(), StepClockEvent.moveToNextStep);
    });

    test('"more time" adds one minute, at most twice per step', () {
      final clock = RoutineStepClock(1)..tick();
      expect(clock.addTime(), isTrue);
      expect(clock.isAsking, isFalse);
      expect(clock.remainingSeconds, 60);
      expect(clock.fractionLeft, 1);

      tickTimes(clock, 60);
      expect(clock.isAsking, isTrue);
      expect(clock.addTime(), isTrue);

      tickTimes(clock, 60);
      expect(clock.canAddTime, isFalse);
      expect(clock.addTime(), isFalse);
      expect(clock.isAsking, isTrue);
    });

    test('"+ دقيقة" while counting adds a minute to the time left', () {
      final clock = RoutineStepClock(45);
      tickTimes(clock, 5);
      expect(clock.addTime(), isTrue);
      expect(clock.remainingSeconds, 100);
      expect(clock.extrasLeft, 1);
      expect(clock.addTime(), isTrue);
      expect(clock.remainingSeconds, 160);
      expect(clock.addTime(), isFalse);
      expect(clock.remainingSeconds, 160);
      expect(clock.isAsking, isFalse);
    });

    test('answering resets the 15-second wait', () {
      final clock = RoutineStepClock(1)..tick();
      tickTimes(clock, 14);
      clock.addTime();
      tickTimes(clock, 60);
      // A fresh question: still two chances before moving on.
      expect(tickTimes(clock, 15).last, StepClockEvent.askForMoreTime);
      expect(tickTimes(clock, 15).last, StepClockEvent.moveToNextStep);
    });
  });

  group('RoutineDayProgress (4.2, 8.2, 8.5)', () {
    test('remembers the step and the finished steps, and survives JSON', () {
      final progress = RoutineDayProgress(day: '2026-12-18')
        ..finishStep('bed', 0, 1)
        ..moveTo('bed', 2);
      final copy = RoutineDayProgress.fromJson(progress.toJson());
      final run = copy.runOf('bed');
      expect(run.currentStep, 2);
      expect(run.doneSteps, {0});
      expect(run.hasStarted, isTrue);
    });

    test('completing a routine marks it done and clears its steps', () {
      final progress = RoutineDayProgress(day: '2026-12-18')
        ..finishStep('bed', 0, 1)
        ..completeRoutine('bed');
      expect(progress.isCompleted('bed'), isTrue);
      expect(progress.runOf('bed').hasStarted, isFalse);
    });

    test('start over begins from the first step', () {
      final progress = RoutineDayProgress(day: '2026-12-18')
        ..finishStep('teeth', 0, 1)
        ..restart('teeth');
      expect(progress.runOf('teeth').currentStep, 0);
      expect(progress.runOf('teeth').doneSteps, isEmpty);
    });

    test('a saved day is only today', () {
      final progress = RoutineDayProgress.today(DateTime(2026, 12, 18, 9));
      expect(progress.isToday(DateTime(2026, 12, 18, 23)), isTrue);
      expect(progress.isToday(DateTime(2026, 12, 19, 7)), isFalse);
    });
  });
}
