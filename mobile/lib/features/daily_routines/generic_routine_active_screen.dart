import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/feedback/praise_on_open.dart';
import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import '../games/widgets/clock_pauses_in_background.dart';
import 'data/routine_progress_storage.dart';
import 'logic/routine_day_progress.dart';
import 'logic/routine_step_clock.dart';
import 'routine_model.dart';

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
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('برافو عليك! 🎉', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF1B4D2E), fontWeight: FontWeight.bold)),
          content: Text('خلصت روتين ${routine.title} براحتك وبنجاح يا بطل! ⭐', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B4D2E),
                  minimumSize: const Size(120, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('حسناً', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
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
    final nextStepTitle = !isLastStep ? routine.steps[currentStepIndex + 1].title : '';
    final guidance = 'دلوقتي: ${currentStep.title}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF1E2A44)),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        isLastStep ? 'الخطوة الأخيرة' : routine.title,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E2A44)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFF4CBB7F), width: 2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: const BoxDecoration(color: Color(0xFFE3F6E8), shape: BoxShape.circle),
                            child: IconButton(
                              icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF4CBB7F)),
                              onPressed: () => _speech.speak(guidance),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              guidance,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                            ),
                          ),
                          const CircleAvatar(backgroundColor: Color(0xFFFFE0B2), child: Text('🐻', style: TextStyle(fontSize: 20))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F9F4),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFF4CBB7F), width: 2),
                      ),
                      child: Column(
                        children: [
                          _StepDots(
                            routine: routine,
                            currentIndex: currentStepIndex,
                            doneSteps: _run.doneSteps,
                          ),
                          const SizedBox(height: 16),
                          _CurrentStepCard(
                            routine: routine,
                            step: currentStep,
                            index: currentStepIndex,
                            nextTitle: nextStepTitle,
                          ),
                          const SizedBox(height: 16),
                          _TimerCard(
                            text: _formatTime(_clock.remainingSeconds),
                            fraction: _clock.fractionLeft,
                            isPaused: isPaused && !_clock.isAsking,
                          ),
                          const SizedBox(height: 16),
                          if (_clock.isAsking)
                            _MoreTimeQuestion(
                              canAddTime: _clock.canAddTime,
                              extrasLeft: _clock.extrasLeft,
                              onMoreTime: _addTime,
                              onFinished: () => _goToNextStep(finished: true),
                              onListen: () => _speech.speak(_clock.canAddTime ? _askWithTime : _askNoTime),
                            )
                          else ...[
                            _AddMinuteButton(
                              extrasLeft: _clock.extrasLeft,
                              onPressed: _clock.canAddTime ? _addTime : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Semantics(
                                  button: true,
                                  label: isPaused ? 'كمّل الوقت' : 'وقّف الوقت',
                                  child: GestureDetector(
                                    onTap: _togglePause,
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF4CBB7F), width: 2)),
                                      child: Icon(isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded, color: const Color(0xFF1B4D2E), size: 32),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _BigButton(
                                    label: 'خلصت',
                                    icon: Icons.check_rounded,
                                    filled: true,
                                    onPressed: () => _goToNextStep(finished: true),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF4CBB7F), width: 2),
                                minimumSize: const Size(64, 56),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                backgroundColor: Colors.white,
                              ),
                              onPressed: () => Navigator.pop(context, false),
                              icon: const Icon(Icons.format_list_numbered_rtl_rounded, color: Color(0xFF1B4D2E)),
                              label: const Text('كل الخطوات', style: TextStyle(color: Color(0xFF1B4D2E), fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.routine, required this.currentIndex, required this.doneSteps});

  final RoutineData routine;
  final int currentIndex;
  final Set<int> doneSteps;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(routine.steps.length, (index) {
          final isActive = index == currentIndex;
          final isDone = doneSteps.contains(index);
          final step = routine.steps[index];
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isActive ? const Color(0xFF1B4D2E) : Colors.transparent, width: 2),
            ),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: isDone ? const Color(0xFF4CBB7F) : Colors.white,
              child: isDone
                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                  : step.imagePath != null
                      ? Image.asset(step.imagePath!, width: 18, height: 18, errorBuilder: (_, __, ___) => Icon(routine.icon, size: 14))
                      : Icon(step.iconData ?? routine.icon, size: 14, color: const Color(0xFF4CBB7F)),
            ),
          );
        }),
      ),
    );
  }
}

class _CurrentStepCard extends StatelessWidget {
  const _CurrentStepCard({required this.routine, required this.step, required this.index, required this.nextTitle});

  final RoutineData routine;
  final RoutineStep step;
  final int index;
  final String nextTitle;

  @override
  Widget build(BuildContext context) {
    final nextStep = index + 1 < routine.steps.length ? routine.steps[index + 1] : null;
    final minutes = step.seconds ~/ 60;
    final secs = step.seconds % 60;
    final estimate = secs == 0 ? '$minutes دقيقة' : '$minutes:${secs.toString().padLeft(2, '0')} دقيقة';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Text('خطوة ${index + 1} من ${routine.steps.length}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
          const SizedBox(height: 12),
          step.imagePath != null
              ? Image.asset(step.imagePath!, width: 110, height: 110, fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(routine.icon, size: 60, color: const Color(0xFF4CBB7F)))
              : Icon(step.iconData ?? routine.icon, size: 60, color: const Color(0xFF4CBB7F)),
          const SizedBox(height: 14),
          Text(step.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.schedule_rounded, size: 18, color: Colors.grey),
              const SizedBox(width: 4),
              Text('حوالي $estimate', style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          if (nextStep == null)
            const Text('دي آخر خطوة، برافو!', style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500))
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('بعدها: ', style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
                if (nextStep.imagePath != null)
                  Image.asset(nextStep.imagePath!, width: 28, height: 28, errorBuilder: (_, __, ___) => const SizedBox.shrink())
                else
                  Icon(nextStep.iconData ?? routine.icon, size: 24, color: const Color(0xFF4CBB7F)),
                const SizedBox(width: 6),
                Flexible(child: Text(nextTitle, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600))),
              ],
            ),
        ],
      ),
    );
  }
}

class _TimerCard extends StatelessWidget {
  const _TimerCard({required this.text, required this.fraction, required this.isPaused});

  final String text;
  final double fraction;
  final bool isPaused;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Text(isPaused ? 'الوقت واقف ⏸' : 'الوقت', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 130,
                height: 130,
                child: CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 10,
                  backgroundColor: const Color(0xFFE8F5E9),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CBB7F)),
                ),
              ),
              Text(text, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
            ],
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFB74D), width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onListen,
                icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF4CBB7F)),
              ),
              const Text('⏰', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  canAddTime ? 'الوقت خلص! خلصت ولا محتاج وقت كمان؟' : 'الوقت خلص! خلصت؟',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Both buttons always show (8.4); "وقت كمان" is greyed out once
              // the two extra minutes of this step are used.
              Expanded(
                child: _BigButton(
                  label: canAddTime ? 'وقت كمان ($extrasLeft)' : 'وقت كمان',
                  icon: Icons.more_time_rounded,
                  filled: false,
                  onPressed: canAddTime ? onMoreTime : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BigButton(
                  label: 'خلصت',
                  icon: Icons.check_rounded,
                  filled: true,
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

/// "+ دقيقة" while the timer counts: one more minute for this step, at most
/// twice per step (requirement 8.4). Shows how many are left.
class _AddMinuteButton extends StatelessWidget {
  const _AddMinuteButton({required this.extrasLeft, required this.onPressed});

  final int extrasLeft;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    const dark = Color(0xFF1B4D2E);
    final enabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: enabled ? const Color(0xFF4CBB7F) : Colors.grey.shade300, width: 2),
          backgroundColor: Colors.white,
          minimumSize: const Size(64, 64),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: onPressed,
        icon: Icon(Icons.more_time_rounded, color: enabled ? dark : Colors.grey, size: 26),
        label: Text(
          enabled ? '+ دقيقة  (فاضل $extrasLeft)' : 'خلّصت الدقايق الزيادة',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: enabled ? dark : Colors.grey),
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.label, required this.icon, required this.filled, required this.onPressed});

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = onPressed == null ? Colors.grey : const Color(0xFF1B4D2E);
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: filled ? Colors.white : dark, size: 26),
        const SizedBox(width: 8),
        Flexible(
          child: Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: filled ? Colors.white : dark)),
        ),
      ],
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
    if (filled) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4D2E), minimumSize: const Size(64, 64), shape: shape),
        onPressed: onPressed,
        child: content,
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: onPressed == null ? Colors.grey.shade300 : const Color(0xFF4CBB7F), width: 2),
        backgroundColor: Colors.white,
        minimumSize: const Size(64, 64),
        shape: shape,
      ),
      onPressed: onPressed,
      child: content,
    );
  }
}
