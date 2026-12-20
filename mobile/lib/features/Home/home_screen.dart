import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import 'home_progress.dart';
import 'home_style.dart';
import 'widgets/section_card.dart';
import 'widgets/welcome_card.dart';
import '../child_follow_up/follow_up_texts.dart';
import '../child_follow_up/widgets/follow_up_home_card.dart';
import '../child_follow_up/widgets/questionnaire_reminder.dart';
import '../games/logic/games_settings.dart';
import '../games/widgets/games_home_card.dart';
import '../parent_lock/parent_lock.dart';
import '../parent_lock/parent_lock_texts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onSectionTap,
    this.gamesSettings,
    this.onGamesTap,
  });

  final ValueChanged<HomeSection>? onSectionTap;

  /// The child's games plan, shown in the "ألعاب الأسبوع" card. No card
  /// without it.
  final GamesSettings? gamesSettings;

  /// Opens the games section.
  final VoidCallback? onGamesTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Told after the frame: the child's page under this one listens to the
    // stars, and it must not be rebuilt while this page is being built.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => StarsManager.instance.enterParentPreview(),
    );
  }

  @override
  void dispose() {
    // Same reason: the tree is locked while this page is being removed.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => StarsManager.instance.exitParentPreview(),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = HomeProgress.instance;
    final stars = StarsManager.instance;

    return Scaffold(
      backgroundColor: HomeStyle.screenBackground,
      appBar: AppBar(
        backgroundColor: HomeStyle.appBarBackground,
        scrolledUnderElevation: 0,
        centerTitle: true,
        // الـ leading بيبدأ من اليمين في RTL فالشمس هتظهر فوق يمين
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.light_mode_outlined,
            color: HomeStyle.primaryText,
          ),
        ),
        title: Text(
          'خطوة بخطوة',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: HomeStyle.headingFont,
            fontWeight: FontWeight.w700,
            color: HomeStyle.primaryText,
          ),
        ),
        // The parents' area is already unlocked here, so the settings open
        // directly. Deleting all data still asks for the lock again.
        actions: [
          IconButton(
            tooltip: ParentLockTexts.settingsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ParentSettingsScreen()),
            ),
            icon: const Icon(
              Icons.settings_outlined,
              color: HomeStyle.primaryText,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([progress, stars]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(HomeStyle.screenPadding),
          children: [
            const WelcomeCard(),
            const SizedBox(height: HomeStyle.cardSpacing),

            // 🌟 كارت عرض نجوم الطفل للأهل (وضع معاينة فقط بدون إضافة نجوم)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFB300), width: 2),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFFFECB3),
                    radius: 22,
                    child: Text('⭐', style: TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'نجوم طفلي اليوم',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'إجمالي النجوم المكتسبة: ${stars.totalStars} ⭐ (التجربة هنا لا تضيف نجومًا)',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF795548),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB300),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${stars.totalStars}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: HomeStyle.cardSpacing),

            // 🌟 كارت الانتقال لعالم الطفل
            GestureDetector(
              onTap: () {
                StarsManager.instance.exitParentPreview();
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F6E8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF4CBB7F), width: 2),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Color(0xFFFFE0B2),
                      radius: 22,
                      child: Text('👶', style: TextStyle(fontSize: 22)),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'دخول لوحة طفلي البصرية 🌟',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B4D2E),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'الدوائر البصرية والأنشطة',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xFF1B4D2E),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: HomeStyle.cardSpacing),

            const QuestionnaireReminder(),
            Text(
              'نبدأ بإيه؟',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: HomeStyle.headingFont,
                fontWeight: FontWeight.w700,
                color: HomeStyle.primaryText,
              ),
            ),
            const SizedBox(height: HomeStyle.cardSpacing),
            _buildSection(
              progress,
              HomeSection.communication,
              title: 'التواصل',
              description: 'أقول وأفهم',
              iconAsset: HomeAssets.communication,
              colors: HomeStyle.communication,
            ),
            _buildSection(
              progress,
              HomeSection.dailyRoutine,
              title: 'الروتين اليومي',
              description: 'يومي خطوة بخطوة',
              iconAsset: HomeAssets.routines,
              colors: HomeStyle.dailyRoutine,
            ),
            _buildSection(
              progress,
              HomeSection.socialSituations,
              title: 'المواقف الاجتماعية',
              description: 'ألعب مع الناس',
              iconAsset: HomeAssets.socialSituations,
              colors: HomeStyle.socialSituations,
            ),
            if (widget.gamesSettings != null) ...[
              GamesHomeCard(
                settings: widget.gamesSettings!,
                onTap: widget.onGamesTap,
              ),
              const SizedBox(height: HomeStyle.cardSpacing),
            ],
            const SizedBox(height: HomeStyle.cardSpacing),
            Text(
              FollowUpTexts.homeHeading,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: HomeStyle.headingFont,
                fontWeight: FontWeight.w700,
                color: HomeStyle.primaryText,
              ),
            ),
            const SizedBox(height: HomeStyle.cardSpacing),
            const FollowUpHomeCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    HomeProgress progress,
    HomeSection section, {
    required String title,
    required String description,
    required String iconAsset,
    required HomeSectionColors colors,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: HomeStyle.cardSpacing),
      child: SectionCard(
        title: title,
        description: description,
        iconAsset: iconAsset,
        colors: colors,
        completed: progress.completedOf(section),
        total: progress.totalOf(section),
        onTap: widget.onSectionTap == null
            ? null
            : () => widget.onSectionTap!(section),
      ),
    );
  }
}
