import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import '../../core/feedback/praise_on_open.dart';
import '../../core/theme/app_fonts.dart';
import '../../shared/widgets/guide_bubble.dart';
import '../../shared/widgets/parent_card.dart';
import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import '../games/widgets/clock_pauses_in_background.dart';
import 'data/routine_progress_storage.dart';
import 'logic/routine_day_progress.dart';
import 'logic/routine_step_clock.dart';
import 'routine_model.dart';
import 'widgets/routine_page.dart';
import 'widgets/routine_parts.dart';

/// Guides the child through one routine, one step at a time, with a
/// countdown for each step (requirement 8.3).
///
/// - "خلصت" moves to the next step.
/// - When the time ends the child is asked aloud whether more time is
///   needed, with two large buttons (requirement 8.4, [RoutineStepClock]).
/// - The timer can be paused, and "كل الخطوات" goes back to the list of
///   steps at any time (requirement 8.5).
/// - The timer stops while the app is in the background (requirement 17.2).
/// - Every step is saved at once, so the child can continue later today
///   from the same step, with a new timer (requirements 4.2, 18.4).
///
/// Pops with true when the whole routine is finished.
class GenericRoutineActiveScreen extends StatefulWidget {
  const GenericRoutineActiveScreen({
    super.key,
    required this.routine,
    required this.progress,
    this.storage = const SharedPreferencesRoutineProgressStorage(),
    this.speech,
  });

  final RoutineData routine;
  final RoutineDayProgress progress;
  final RoutineProgressStorage storage;

  /// Reads the questions aloud; the phone's voice when not given.
  final SpeechService? speech;

  @override
  State<GenericRoutineActiveScreen> createState() =>
      _GenericRoutineActiveScreenState();
}

class _GenericRoutineActiveScreenState extends State<GenericRoutineActiveScreen>
    with ClockPausesInBackground<GenericRoutineActiveScreen> {
  static const String _askWithTime = 'الوقت خلص. خلصت؟ ولا محتاج وقت كمان؟';
  static const String _askNoTime = 'الوقت خلص. خلصت؟';

  late final SpeechService _speech = widget.speech ?? FlutterTtsSpeechService();
  late int currentStepIndex;
  late RoutineStepClock _clock;
  bool isPaused = false;
  bool _isFinishing = false;
  Timer? _timer;

  RoutineData get routine => widget.routine;
  RoutineRun get _run => widget.progress.runOf(routine.id);

  @override
  Timer? get clock => _timer;

  @override
  void initState() {
    super.initState();
    currentStepIndex = _run.currentStep.clamp(0, routine.steps.length - 1);
    _clock = RoutineStepClock(routine.steps[currentStepIndex].seconds);
    startClock();
  }

  @override
  void startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onSecond());
  }

  void _onSecond() {
    if (isPaused || _isFinishing) return;
    final event = _clock.tick();
    setState(() {});
    switch (event) {
      case StepClockEvent.none:
        break;
      case StepClockEvent.askForMoreTime:
        _speech.speak(_clock.canAddTime ? _askWithTime : _askNoTime);
      case StepClockEvent.moveToNextStep:
        _goToNextStep(finished: false);
    }
  }

  void _addTime() {
    if (!_clock.addTime()) return;
    _speech.stop();
    setState(() {});
  }

  void _togglePause() => setState(() => isPaused = !isPaused);

  Future<void> _goToNextStep({required bool finished}) async {
    if (_isFinishing) return;
    _speech.stop();
    final isLastStep = currentStepIndex == routine.steps.length - 1;
    if (isLastStep) {
      _isFinishing = true;
      _timer?.cancel();
      widget.progress.completeRoutine(routine.id);
      await widget.storage.write(widget.progress);
      if (!mounted) return;
      await _showCompletion();
      // Also when the phone's back button closed the message, so the star of
      // a finished routine is never lost (4.1).
      if (mounted) Navigator.pop(context, true);
      return;
    }

    final next = currentStepIndex + 1;
    if (finished) {
      widget.progress.finishStep(routine.id, currentStepIndex, next);
    } else {
      widget.progress.moveTo(routine.id, next);
    }
    setState(() {
      currentStepIndex = next;
      _clock = RoutineStepClock(routine.steps[next].seconds);
      isPaused = false;
    });
    await widget.storage.write(widget.progress);
  }

  Future<void> _showCompletion() {
    _speech.speak('برافو عليك! خلصت ${routine.title}.');
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PraiseOnOpen(
        child: RoutineDoneDialog(
          title: 'برافو عليك! 🎉',
          message: 'خلصت روتين ${routine.title} براحتك وبنجاح يا بطل! ⭐',
          onClose: () => Navigator.pop(dialogContext),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _speech.stop();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = routine.steps[currentStepIndex];
    final isLastStep = currentStepIndex == routine.steps.length - 1;
    final nextStepTitle = !isLastStep
        ? routine.steps[currentStepIndex + 1].title
        : '';
    final guidance = 'دلوقتي: ${currentStep.title}';

    return RoutinePage(
      title: isLastStep ? 'الخطوة الأخيرة' : routine.title,
      onBack: () => Navigator.pop(context, false),
      guidance: guidance,
      onListen: () => _speech.speak(guidance),
      children: [
        _StepDots(
          routine: routine,
          currentIndex: currentStepIndex,
          doneSteps: _run.doneSteps,
        ),
        const SizedBox(height: 14),
        _CurrentStepCard(
          routine: routine,
          step: currentStep,
          index: currentStepIndex,
          nextTitle: nextStepTitle,
        ),
        const SizedBox(height: 14),
        if (_clock.isAsking)
          _MoreTimeQuestion(
            canAddTime: _clock.canAddTime,
            extrasLeft: _clock.extrasLeft,
            onMoreTime: _addTime,
            onFinished: () => _goToNextStep(finished: true),
            onListen: () =>
                _speech.speak(_clock.canAddTime ? _askWithTime : _askNoTime),
          )
        else ...[
          _TimerCard(
            text: _formatTime(_clock.remainingSeconds),
            fraction: _clock.fractionLeft,
            isPaused: isPaused,
            onTogglePause: _togglePause,
          ),
          const SizedBox(height: 14),
          RoutineButton(
            label: 'خلصت',
            icon: Icons.check_rounded,
            onPressed: () => _goToNextStep(finished: true),
          ),
          const SizedBox(height: 12),
          RoutineButton(
            // One more minute for this step, at most twice (8.4).
            label: _clock.canAddTime
                ? '+ دقيقة  (فاضل ${_clock.extrasLeft})'
                : 'خلّصت الدقايق الزيادة',
            icon: Icons.more_time_rounded,
            isPrimary: false,
            onPressed: _clock.canAddTime ? _addTime : null,
          ),
        ],
        const SizedBox(height: 8),
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(64, 56)),
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.format_list_numbered_rtl_rounded),
          label: const Text('كل الخطوات'),
        ),
      ],
    );
  }
}

/// The steps in a row: done ones are checked, the open one has a ring.
class _StepDots extends StatelessWidget {
  const _StepDots({
    required this.routine,
    required this.currentIndex,
    required this.doneSteps,
  });

  final RoutineData routine;
  final int currentIndex;
  final Set<int> doneSteps;

  static const double _size = 46;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (index, step) in routine.steps.indexed)
              Container(
                width: _size,
                height: _size,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: doneSteps.contains(index)
                      ? AppColors.primary
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: index == currentIndex
                        ? AppColors.secondary
                        : AppColors.line,
                    width: index == currentIndex ? 3 : 1,
                  ),
                ),
                child: doneSteps.contains(index)
                    ? const Icon(
                        Icons.check_rounded,
                        size: 24,
                        color: Colors.white,
                      )
                    : StepPicture(
                        imagePath: step.imagePath,
                        icon: step.iconData ?? routine.icon,
                        size: 28,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CurrentStepCard extends StatelessWidget {
  const _CurrentStepCard({
    required this.routine,
    required this.step,
    required this.index,
    required this.nextTitle,
  });

  final RoutineData routine;
  final RoutineStep step;
  final int index;
  final String nextTitle;

  static const TextStyle _nextStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedText,
  );

  @override
  Widget build(BuildContext context) {
    final nextStep = index + 1 < routine.steps.length
        ? routine.steps[index + 1]
        : null;
    final minutes = step.seconds ~/ 60;
    final secs = step.seconds % 60;
    final estimate = secs == 0
        ? '$minutes دقيقة'
        : '$minutes:${secs.toString().padLeft(2, '0')} دقيقة';

    return ParentCard(
      child: Column(
        children: [
          RoutineTag(
            'خطوة ${index + 1} من ${routine.steps.length}',
            background: AppColors.primarySoft,
            foreground: AppColors.primaryDark,
          ),
          const SizedBox(height: 10),
          StepPicture(
            imagePath: step.imagePath,
            icon: step.iconData ?? routine.icon,
            size: 180,
          ),
          const SizedBox(height: 10),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          IconNote(icon: Icons.schedule_rounded, text: 'حوالي $estimate'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          if (nextStep == null)
            const Text('دي آخر خطوة، برافو!', style: _nextStyle)
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('بعدها: ', style: _nextStyle),
                StepPicture(
                  imagePath: nextStep.imagePath,
                  icon: nextStep.iconData ?? routine.icon,
                  size: 36,
                ),
                const SizedBox(width: 6),
                Flexible(child: Text(nextTitle, style: _nextStyle)),
              ],
            ),
        ],
      ),
    );
  }
}

/// The time left: a ring that empties, with a button that stops the time.
class _TimerCard extends StatelessWidget {
  const _TimerCard({
    required this.text,
    required this.fraction,
    required this.isPaused,
    required this.onTogglePause,
  });

  final String text;
  final double fraction;
  final bool isPaused;
  final VoidCallback onTogglePause;

  static const double _ringSize = 104;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: _ringSize,
                child: CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.track,
                  color: AppColors.primary,
                ),
              ),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isPaused ? 'الوقت واقف ⏸' : 'الوقت',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: isPaused ? 'كمّل الوقت' : 'وقّف الوقت',
            child: IconButton(
              onPressed: onTogglePause,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(64),
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.primaryDark,
              ),
              icon: Icon(
                isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                size: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The question when the time of a step ends (requirement 8.4).
class _MoreTimeQuestion extends StatelessWidget {
  const _MoreTimeQuestion({
    required this.canAddTime,
    required this.extrasLeft,
    required this.onMoreTime,
    required this.onFinished,
    required this.onListen,
  });

  final bool canAddTime;
  final int extrasLeft;
  final VoidCallback onMoreTime;
  final VoidCallback onFinished;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      color: AppColors.rewardSoft,
      borderColor: AppColors.reward,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.alarm_rounded,
                size: 34,
                color: AppColors.onReward,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  canAddTime
                      ? 'الوقت خلص! خلصت ولا محتاج وقت كمان؟'
                      : 'الوقت خلص! خلصت؟',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onReward,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ListenButton(onPressed: onListen),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Both buttons always show (8.4); "وقت كمان" is greyed out once
              // the two extra minutes of this step are used.
              Expanded(
                child: RoutineButton(
                  label: canAddTime ? 'وقت كمان ($extrasLeft)' : 'وقت كمان',
                  icon: Icons.more_time_rounded,
                  isPrimary: false,
                  onPressed: canAddTime ? onMoreTime : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RoutineButton(
                  label: 'خلصت',
                  icon: Icons.check_rounded,
                  onPressed: onFinished,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
