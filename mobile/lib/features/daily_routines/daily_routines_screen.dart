import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import '../../shared/widgets/section_art.dart';
import '../../shared/widgets/section_hero.dart';
import '../../shared/widgets/section_top_bar.dart';
import '../social_situations/widgets/activity_card.dart';
import '../Home/home_progress.dart';
import 'routine_details_screen.dart'; // استيراد صفحة تفاصيل الروتين
import 'self_reliance_categories_screen.dart'; // استيراد صفحة أنشطة أعتمد على نفسي

class DailyRoutinesScreen extends StatelessWidget {
  const DailyRoutinesScreen({super.key, required this.onBack});

  /// بيرجّع المستخدم لتاب الرئيسية (بييجي من AppShell).
  final VoidCallback onBack;

  static const double _baseCardHeight = 220;

  @override
  Widget build(BuildContext context) {
    final progress = HomeProgress.instance;
    const section = HomeSection.dailyRoutine;
    final cardHeight = MediaQuery.textScalerOf(context).scale(_baseCardHeight);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // شريط علوي مشترك: زر الرجوع للرئيسية
            SectionTopBar(onBack: onBack),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  children: [
                    ListenableBuilder(
                      listenable: progress,
                      builder: (context, _) => SectionHero(
                        title: 'الروتين اليومي',
                        subtitle:
                            'أنجزت ${progress.completedOf(section)} من '
                            '${progress.totalOf(section)} نشاط النهارده',
                        art: const SectionArt(SectionArtKind.routine),
                        progress: progress.shareOf(section),
                      ),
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
                              art: SectionArtKind.daySteps,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RoutineDetailsScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _RoutineCard(
                              title: 'الاعتماد على النفس',
                              art: SectionArtKind.selfReliance,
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
    required this.art,
    required this.onTap,
  });

  final String title;
  final SectionArtKind art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      title: title,
      icon: SectionArt(art),
      backgroundColor: AppColors.card,
      edgeColor: AppColors.cardEdge,
      textColor: AppColors.primaryDark,
      onTap: onTap,
    );
  }
}
