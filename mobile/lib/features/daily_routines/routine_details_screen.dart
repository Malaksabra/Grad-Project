import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../communication/services/flutter_tts_speech_service.dart';
import '../communication/services/speech_service.dart';
import 'data/routine_progress_storage.dart';
import 'generic_routine_list_screen.dart';
import 'logic/routine_day_progress.dart';
import 'routine_model.dart';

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
        builder: (_) => GenericRoutineListScreen(
          routine: routine,
          storage: widget.storage,
        ),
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
                    icon: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF1E2A44),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'الصبح',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2A44),
                        ),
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
                        border: Border.all(
                          color: const Color(0xFF4CBB7F),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFFE3F6E8),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                color: Color(0xFF4CBB7F),
                              ),
                              onPressed: () => _speech.speak(_guidance),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              _guidance,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B4D2E),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const CircleAvatar(
                            backgroundColor: Color(0xFFFFE0B2),
                            child: Text('🐻', style: TextStyle(fontSize: 20)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F6E8),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFF4CBB7F),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'جدول الروتين',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B4D2E),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  'الوقت كله $_totalTime',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF1B4D2E),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (progress == null)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (currentIndex == -1)
                            const _AllDoneBanner(),
                          if (progress != null)
                            for (var i = 0; i < morningRoutinesData.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: _buildItem(i, progress, currentIndex),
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

  Widget _buildItem(int index, RoutineDayProgress progress, int currentIndex) {
    final routine = morningRoutinesData[index];
    if (progress.isCompleted(routine.id)) {
      return _buildDoneItem(routine.title, routine.icon);
    }
    if (index == currentIndex) {
      return _buildActiveItem(
        routine.totalTimeString,
        routine.title,
        routine.icon,
        progress.runOf(routine.id).hasStarted,
        () => _openRoutine(index),
      );
    }
    return _buildRoutineItem(routine.totalTimeString, routine.title, routine.icon);
  }

  Widget _buildDoneItem(String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF4CBB7F), size: 24),
              SizedBox(width: 6),
              Text(
                'خلصت',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CBB7F),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4D2E),
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, color: const Color(0xFF6C7BD9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveItem(
    String time,
    String title,
    IconData icon,
    bool hasStarted,
    VoidCallback onTap,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1B4D2E), width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B4D2E),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(icon, color: const Color(0xFF6C7BD9)),
                ],
              ),
              const Text(
                'دلوقتي',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CBB7F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B4D2E),
                minimumSize: const Size(64, 64),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: onTap,
              child: Text(
                hasStarted ? 'نكمّل' : 'نبدأ',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoutineItem(String time, String title, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_rounded, color: Colors.grey, size: 18),
              const SizedBox(width: 6),
              Text(
                time,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B4D2E),
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, color: const Color(0xFF6C7BD9), size: 22),
            ],
          ),
        ],
      ),
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Text('🎉', style: TextStyle(fontSize: 26)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'برافو! خلصت روتين الصبح كله النهارده.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4D2E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
