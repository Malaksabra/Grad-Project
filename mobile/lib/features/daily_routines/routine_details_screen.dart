import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../shared/widgets/parent_card.dart';
import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import 'data/routine_progress_storage.dart';
import 'generic_routine_list_screen.dart';
import 'logic/routine_day_progress.dart';
import 'routine_model.dart';
import 'widgets/routine_page.dart';
import 'widgets/routine_parts.dart';

/// The morning schedule (requirement 8.2): the routines in a fixed order.
/// A routine opens only after the one before it is done, and done routines
/// are shown as done for the rest of the day.
class RoutineDetailsScreen extends StatefulWidget {
  const RoutineDetailsScreen({
    super.key,
    this.storage = const SharedPreferencesRoutineProgressStorage(),
  });

  final RoutineProgressStorage storage;

  @override
  State<RoutineDetailsScreen> createState() => _RoutineDetailsScreenState();
}

class _RoutineDetailsScreenState extends State<RoutineDetailsScreen> {
  static const String _guidance =
      'ده جدول الروتين بتاعنا. هنعمل كل حاجة بالترتيب وبشكل جميل!';

  final SpeechService _speech = FlutterTtsSpeechService();
  RoutineDayProgress? _progress;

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

  /// The first routine that is not done yet is the one the child can open.
  int get _currentIndex {
    final progress = _progress;
    if (progress == null) return -1;
    return morningRoutinesData.indexWhere((r) => !progress.isCompleted(r.id));
  }

  Future<void> _openRoutine(int index) async {
    final routine = morningRoutinesData[index];
    await _speech.stop();
    if (!mounted) return;
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GenericRoutineListScreen(routine: routine, storage: widget.storage),
      ),
    );
    if (completed == true) {
      await StarsManager.instance.awardStarForUnit(
        type: StarUnitType.routine,
        unitId: 'morning_$index',
      );
    }
    await _load();
  }

  String get _totalTime {
    final seconds = morningRoutinesData
        .expand((r) => r.steps)
        .fold<int>(0, (sum, step) => sum + step.seconds);
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final currentIndex = _currentIndex;

    return RoutinePage(
      title: 'الصبح',
      onBack: () => Navigator.pop(context),
      guidance: _guidance,
      onListen: () => _speech.speak(_guidance),
      children: [
        RoutineHeading('جدول الروتين', note: 'الوقت كله $_totalTime'),
        if (progress == null)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else ...[
          if (currentIndex == -1) const _AllDoneBanner(),
          for (var i = 0; i < morningRoutinesData.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ScheduleItem(
                routine: morningRoutinesData[i],
                isDone: progress.isCompleted(morningRoutinesData[i].id),
                isCurrent: i == currentIndex,
                hasStarted: progress
                    .runOf(morningRoutinesData[i].id)
                    .hasStarted,
                onOpen: () => _openRoutine(i),
              ),
            ),
        ],
      ],
    );
  }
}

/// One routine of the schedule: done, open now, or still locked.
class _ScheduleItem extends StatelessWidget {
  const _ScheduleItem({
    required this.routine,
    required this.isDone,
    required this.isCurrent,
    required this.hasStarted,
    required this.onOpen,
  });

  final RoutineData routine;
  final bool isDone;
  final bool isCurrent;
  final bool hasStarted;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    // A done routine is done, even when it is the one of the moment.
    final isOpen = isCurrent && !isDone;

    return ParentCard(
      borderColor: isOpen ? AppColors.primary : AppColors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SoftIconBox(
                color: isOpen
                    ? AppColors.primary
                    : isDone
                    ? AppColors.successSoft
                    : AppColors.track,
                child: Icon(
                  routine.icon,
                  size: 28,
                  color: isOpen
                      ? Colors.white
                      : isDone
                      ? AppColors.success
                      : AppColors.mutedText,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    if (!isDone)
                      IconNote(
                        icon: Icons.schedule_rounded,
                        text: routine.totalTimeString,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isDone)
                const Row(
                  children: [
                    Text(
                      'خلصت',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 28,
                    ),
                  ],
                )
              else if (isOpen)
                const RoutineTag('دلوقتي')
              else
                const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.mutedText,
                  size: 22,
                ),
            ],
          ),
          if (isOpen) ...[
            const SizedBox(height: 14),
            RoutineButton(
              label: hasStarted ? 'نكمّل' : 'نبدأ',
              icon: Icons.play_arrow_rounded,
              onPressed: onOpen,
            ),
          ],
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: ParentCard(
        color: AppColors.rewardSoft,
        borderColor: AppColors.reward,
        child: Row(
          children: [
            Icon(Icons.star_rounded, size: 40, color: AppColors.reward),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'برافو! خلصت روتين الصبح كله النهارده.',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onReward,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
