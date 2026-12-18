import 'package:flutter/material.dart';

import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import 'data/routine_progress_storage.dart';
import 'generic_routine_active_screen.dart';
import 'logic/routine_day_progress.dart';
import 'routine_model.dart';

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
  static const String _guidance = 'ده جدول الصبح. هنعمل كل حاجة بالترتيب وبهدوء.';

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
                  const Expanded(
                    child: Center(
                      child: Text('الصبح', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E2A44))),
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
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: const BoxDecoration(color: Color(0xFFE3F6E8), shape: BoxShape.circle),
                            child: IconButton(
                              icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF4CBB7F)),
                              onPressed: () => _speech.speak(_guidance),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(_guidance, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                          ),
                          const CircleAvatar(backgroundColor: Color(0xFFFFE0B2), child: Text('🐻', style: TextStyle(fontSize: 20))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F6E8),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: const Color(0xFF4CBB7F), width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text('خطوات: ${routine.title}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                                child: Text('الوقت كله ${routine.totalTimeString}', style: const TextStyle(fontSize: 12, color: Color(0xFF1B4D2E), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...List.generate(routine.steps.length, (index) {
                            final step = routine.steps[index];
                            final isDone = run?.doneSteps.contains(index) ?? false;
                            final isCurrent = hasStarted && run!.currentStep == index;
                            final minutes = step.seconds ~/ 60;
                            final secs = step.seconds % 60;
                            final timeFormatted = '$minutes:${secs.toString().padLeft(2, '0')}';

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isDone ? const Color(0xFFF2F9F4) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: isCurrent ? Border.all(color: const Color(0xFF1B4D2E), width: 2) : null,
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3))],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  isDone
                                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFF4CBB7F), size: 26)
                                      : Text(timeFormatted, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF1B4D2E),
                                        decoration: isDone ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      step.imagePath != null
                                          ? Image.asset(step.imagePath!, width: 34, height: 34, fit: BoxFit.contain, errorBuilder: (_, __, ___) => Icon(routine.icon, color: const Color(0xFF4CBB7F)))
                                          : Icon(step.iconData ?? routine.icon, color: const Color(0xFF4CBB7F), size: 34),
                                      const SizedBox(width: 8),
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: isDone ? const Color(0xFF4CBB7F) : const Color(0xFFE3F6E8),
                                        child: Text('${index + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDone ? Colors.white : const Color(0xFF1B4D2E))),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFF4CBB7F), width: 2),
                                    minimumSize: const Size(64, 56),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: hasStarted
                                      ? () => _start(fromBeginning: true)
                                      : () => Navigator.pop(context, false),
                                  child: Text(
                                    hasStarted ? 'من الأول' : 'رجوع',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1B4D2E),
                                    minimumSize: const Size(64, 56),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  ),
                                  onPressed: progress == null ? null : () => _start(fromBeginning: false),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.play_arrow_rounded, color: Colors.white),
                                      const SizedBox(width: 6),
                                      Text(hasStarted ? 'نكمّل' : 'نبدأ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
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
