/// What the screen should do after one second of a routine step.
enum StepClockEvent {
  /// Nothing new: just show the new time.
  none,

  /// The time ran out, or the child did not answer: ask aloud whether
  /// more time is needed (requirement 8.4).
  askForMoreTime,

  /// The child did not answer twice: move to the next step (8.4).
  moveToNextStep,
}

/// The countdown of one routine step, with the "more time" rule of
/// requirement 8.4:
/// - when the time ends, the child is asked whether more time is needed;
/// - "more time" adds one minute, at most twice per step;
/// - with no answer for 15 seconds the question is asked once more, and
///   after another 15 seconds the routine moves to the next step.
///
/// It knows nothing about real timers, so it can be tested on its own:
/// the screen calls [tick] once a second while the clock is not paused.
class RoutineStepClock {
  RoutineStepClock(int stepSeconds)
      : remainingSeconds = stepSeconds,
        totalSeconds = stepSeconds;

  static const int extraSeconds = 60;
  static const int maxExtras = 2;
  static const int answerWaitSeconds = 15;

  /// Seconds left on the countdown.
  int remainingSeconds;

  /// The length of the current countdown (the step, or the extra minute).
  int totalSeconds;

  int _extrasUsed = 0;
  int _timesAsked = 0;
  int _waitedSeconds = 0;

  /// True while the time is over and the child is being asked.
  bool get isAsking => _timesAsked > 0;

  /// True if the child can still get one more minute for this step.
  bool get canAddTime => _extrasUsed < maxExtras;

  int get extrasUsed => _extrasUsed;

  /// From 1 to 0, for the progress ring.
  double get fractionLeft =>
      totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;

  StepClockEvent tick() {
    if (!isAsking) {
      if (remainingSeconds > 0) remainingSeconds--;
      if (remainingSeconds > 0) return StepClockEvent.none;
      _timesAsked = 1;
      _waitedSeconds = 0;
      return StepClockEvent.askForMoreTime;
    }

    _waitedSeconds++;
    if (_waitedSeconds < answerWaitSeconds) return StepClockEvent.none;
    if (_timesAsked == 1) {
      _timesAsked = 2;
      _waitedSeconds = 0;
      return StepClockEvent.askForMoreTime;
    }
    return StepClockEvent.moveToNextStep;
  }

  /// How many more minutes the child can still add to this step.
  int get extrasLeft => maxExtras - _extrasUsed;

  /// The child pressed "+ دقيقة", while the timer is counting or after the
  /// time ended. Adds one minute, at most twice per step. Returns false if
  /// no more time is allowed.
  bool addTime() {
    if (!canAddTime) return false;
    _extrasUsed++;
    if (isAsking) {
      _timesAsked = 0;
      _waitedSeconds = 0;
      remainingSeconds = extraSeconds;
      totalSeconds = extraSeconds;
    } else {
      remainingSeconds += extraSeconds;
      totalSeconds += extraSeconds;
    }
    return true;
  }
}
