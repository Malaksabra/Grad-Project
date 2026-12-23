import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import '../../shared/widgets/section_art.dart';
import '../../shared/widgets/section_hero.dart';
import '../../shared/widgets/section_top_bar.dart';
import '../social_situations/widgets/activity_card.dart';
import 'data/routine_progress_storage.dart';
import 'routine_details_screen.dart'; // استيراد صفحة تفاصيل الروتين
import 'routine_model.dart';
import 'self_reliance_categories_screen.dart'; // استيراد صفحة أنشطة أعتمد على نفسي

class DailyRoutinesScreen extends StatefulWidget {
  const DailyRoutinesScreen({super.key, required this.onBack});

  /// بيرجّع المستخدم لتاب الرئيسية (بييجي من AppShell).
  final VoidCallback onBack;

  @override
  State<DailyRoutinesScreen> createState() => _DailyRoutinesScreenState();
}

class _DailyRoutinesScreenState extends State<DailyRoutinesScreen> {
  static const double _baseCardHeight = 220;

  int _doneRoutines = 0;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  /// How many morning routines the child finished today.
  Future<void> _loadProgress() async {
    final progress = await const SharedPreferencesRoutineProgressStorage()
        .readToday();
    if (!mounted) return;
    setState(() => _doneRoutines = progress.completedRoutines.length);
  }

  @override
  Widget build(BuildContext context) {
    final total = morningRoutinesData.length;
    final cardHeight = MediaQuery.textScalerOf(context).scale(_baseCardHeight);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // شريط علوي مشترك: زر الرجوع للرئيسية
            SectionTopBar(onBack: widget.onBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  children: [
                    SectionHero(
                      title: 'الروتين اليومي',
                      subtitle: 'أنجزت $_doneRoutines من $total روتين النهارده',
                      art: const SectionArt(SectionArtKind.routine),
                      progress: _doneRoutines / total,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: cardHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _RoutineCard(
                              title: 'الروتين اليومي',
                              imagePath:
                                  'assets/images/daily_routines/image3.png',
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RoutineDetailsScreen(),
                                  ),
                                );
                                await _loadProgress();
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _RoutineCard(
                              title: 'الاعتماد على النفس',
                              imagePath:
                                  'assets/images/daily_routines/image4.jpg',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SelfRelianceCategoriesScreen(),
                                  ),
                                );
                              },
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

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.title,
    required this.imagePath,
    required this.onTap,
  });

  final String title;
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      title: title,
      icon: Image.asset(imagePath, fit: BoxFit.contain),
      backgroundColor: AppColors.card,
      panelColor: AppColors.card,
      edgeColor: AppColors.cardEdge,
      textColor: AppColors.primaryDark,
      onTap: onTap,
    );
  }
}
