import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import '../../shared/widgets/parent_card.dart';
import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import 'data/routine_progress_storage.dart';
import 'generic_routine_active_screen.dart';
import 'logic/routine_day_progress.dart';
import 'routine_model.dart';
import 'widgets/routine_page.dart';
import 'widgets/routine_parts.dart';

/// The list of steps of one routine. It marks the steps finished in the
/// current session (requirement 8.5) and lets the child continue from where
/// they stopped today, or start over (requirement 4.2).
///
/// Pops with true when the whole routine is finished.
class GenericRoutineListScreen extends StatefulWidget {
  const GenericRoutineListScreen({
    super.key,
    required this.routine,
    this.storage = const SharedPreferencesRoutineProgressStorage(),
    this.speech,
  });

  final RoutineData routine;
  final RoutineProgressStorage storage;

  /// Reads aloud; the phone's voice when not given.
  final SpeechService? speech;

  @override
  State<GenericRoutineListScreen> createState() =>
      _GenericRoutineListScreenState();
}

class _GenericRoutineListScreenState extends State<GenericRoutineListScreen> {
  static const String _guidance =
      'ده جدول الصبح. هنعمل كل حاجة بالترتيب وبهدوء.';

  late final SpeechService _speech = widget.speech ?? FlutterTtsSpeechService();
  RoutineDayProgress? _progress;

  RoutineData get routine => widget.routine;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final progress = await widget.storage.readToday();
    if (!mounted) return;
    setState(() => _progress = progress);
  }

  Future<void> _start({required bool fromBeginning}) async {
    final progress = _progress;
    if (progress == null) return;
    if (fromBeginning) {
      progress.restart(routine.id);
      await widget.storage.write(progress);
    }
    await _speech.stop();
    if (!mounted) return;
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GenericRoutineActiveScreen(
          routine: routine,
          progress: progress,
          storage: widget.storage,
          speech: widget.speech,
        ),
      ),
    );
    if (!mounted) return;
    if (completed == true) {
      Navigator.pop(context, true);
    } else {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final run = progress?.runOf(routine.id);
    final hasStarted = run?.hasStarted ?? false;

    return RoutinePage(
      title: 'الصبح',
      onBack: () => Navigator.pop(context, false),
      guidance: _guidance,
      onListen: () => _speech.speak(_guidance),
      children: [
        RoutineHeading(
          'خطوات: ${routine.title}',
          note: 'الوقت كله ${routine.totalTimeString}',
        ),
        ParentCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (final (index, step) in routine.steps.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _StepRow(
                  number: index + 1,
                  step: step,
                  fallbackIcon: routine.icon,
                  isDone: run?.doneSteps.contains(index) ?? false,
                  isCurrent: hasStarted && run!.currentStep == index,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: RoutineButton(
                label: hasStarted ? 'نكمّل' : 'نبدأ',
                icon: Icons.play_arrow_rounded,
                onPressed: progress == null
                    ? null
                    : () => _start(fromBeginning: false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: RoutineButton(
                label: hasStarted ? 'من الأول' : 'رجوع',
                isPrimary: false,
                onPressed: hasStarted
                    ? () => _start(fromBeginning: true)
                    : () => Navigator.pop(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One step: its number, its picture, its name, and how long it takes or
/// that it is done.
class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.step,
    required this.fallbackIcon,
    required this.isDone,
    required this.isCurrent,
  });

  final int number;
  final RoutineStep step;
  final IconData fallbackIcon;
  final bool isDone;
  final bool isCurrent;

  static const double _numberSize = 32;
  static const double _pictureSize = 56;

  String get _time =>
      '${step.seconds ~/ 60}:${(step.seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isStrong = isDone || isCurrent;

    return ColoredBox(
      color: isCurrent ? AppColors.primarySoft : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: _numberSize,
              height: _numberSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isStrong ? AppColors.primary : AppColors.track,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$number',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: isStrong ? Colors.white : AppColors.text,
                ),
              ),
            ),
            const SizedBox(width: 12),
            StepPicture(
              imagePath: step.imagePath,
              icon: step.iconData ?? fallbackIcon,
              size: _pictureSize,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                step.title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: isDone ? AppColors.mutedText : AppColors.text,
                  decoration: isDone ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (isDone)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 28,
              )
            else
              Text(
                _time,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedText,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
