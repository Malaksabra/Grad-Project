import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../shared/widgets/parent_card.dart';
import '../../shared/widgets/section_art.dart';
import '../child_profile/character/child_friend.dart';
import '../child_follow_up/follow_up_texts.dart';
import '../child_follow_up/logic/session_evaluations.dart';
import '../child_follow_up/models/session_evaluation.dart';
import '../child_follow_up/questionnaire_texts.dart';
import '../child_follow_up/screens/child_follow_up_screen.dart';
import '../child_follow_up/widgets/questionnaire_reminder.dart';
import '../child_profile/current_child.dart';
import '../games/logic/games_settings.dart';
import '../games/widgets/games_home_card.dart';
import '../parent_lock/parent_lock.dart';
import '../parent_lock/parent_lock_texts.dart';
import 'home_progress.dart';
import 'widgets/welcome_card.dart';

/// The parents' home page, read from top to bottom: the greeting, the way to
/// the child's page, reminders, today, what the child is learning, and the
/// child's follow-up.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onSectionTap,
    this.gamesSettings,
    this.onGamesTap,
  });

  final ValueChanged<HomeSection>? onSectionTap;

  /// The child's games plan, shown with the sections.
  final GamesSettings? gamesSettings;

  /// Opens the games section.
  final VoidCallback? onGamesTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _padding = 20;
  static const double _gap = 22;
  static const double _cardGap = 14;
  static const double _headingGap = 12;

  final SessionEvaluations _sessions = SessionEvaluations.instance;

  @override
  void initState() {
    super.initState();
    _sessions.load();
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

  void _openChildPage() {
    StarsManager.instance.exitParentPreview();
    Navigator.pop(context);
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  // The parents' area is already unlocked here, so the settings open
  // directly. Deleting all data still asks for the lock again.
  void _openSettings() => _push(const ParentSettingsScreen());

  void _openFollowUp() => _push(const ChildFollowUpScreen());

  @override
  Widget build(BuildContext context) {
    final progress = HomeProgress.instance;
    final stars = StarsManager.instance;
    final games = widget.gamesSettings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        centerTitle: false,
        shape: const Border(bottom: BorderSide(color: AppColors.line)),
        title: const Text(
          'خطوة بخطوة',
          style: TextStyle(
            fontFamily: AppFonts.display,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        actions: [
          IconButton(
            tooltip: ParentLockTexts.settingsTitle,
            icon: const Icon(Icons.settings_outlined, color: AppColors.text),
            onPressed: _openSettings,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          progress,
          stars,
          _sessions,
          if (games != null) games,
        ]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(_padding),
          children: [
            const Row(
              children: [
                Expanded(child: WelcomeCard()),
                SizedBox(width: 12),
                ChildFriendFace(size: 72),
              ],
            ),
            const SizedBox(height: _gap),
            _ChildPageCard(onTap: _openChildPage),
            const SizedBox(height: _gap),
            const QuestionnaireReminder(),
            _TodayCard(
              stars: stars.totalStars,
              doneActivities: HomeSection.values
                  .map(progress.completedOf)
                  .fold(0, (sum, done) => sum + done),
            ),
            const SizedBox(height: _gap),
            const _Heading('بيتعلّم إيه'),
            const SizedBox(height: _headingGap),
            for (final section in HomeSection.values) ...[
              _SectionCard(
                section: section,
                done: progress.completedOf(section),
                total: progress.totalOf(section),
                onTap: widget.onSectionTap == null
                    ? null
                    : () => widget.onSectionTap!(section),
              ),
              const SizedBox(height: _cardGap),
            ],
            if (games != null)
              GamesHomeCard(settings: games, onTap: widget.onGamesTap),
            const SizedBox(height: _gap),
            const _Heading(FollowUpTexts.homeHeading),
            const SizedBox(height: _headingGap),
            _FollowUpGrid(
              lastSessionNote: FollowUpTexts.lastSessionLine(
                _sessions.lastSession?.date,
                dateOnly(DateTime.now()),
              ),
              onFollowUpTap: _openFollowUp,
              onChildTap: _openSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.text,
      ),
    );
  }
}

/// The big dark card that hands the phone back to the child.
class _ChildPageCard extends StatelessWidget {
  const _ChildPageCard({required this.onTap});

  final VoidCallback onTap;

  static const double _gap = 14;
  static const Color _iconCircle = Color(0x29FFFFFF);
  static const Color _softWhite = Color(0xE6FFFFFF);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ParentCard(
      onTap: onTap,
      color: AppColors.primary,
      borderColor: AppColors.primary,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: _iconCircle,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smartphone_rounded, color: Colors.white),
          ),
          const SizedBox(width: _gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder(
                  valueListenable: CurrentChild.instance,
                  builder: (context, child, _) => Text(
                    'شاشة ${child?.name ?? 'طفلكم'}',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'افتحوها وسلّموا الموبايل لطفلكم',
                  style: textTheme.bodyMedium?.copyWith(color: _softWhite),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, color: Colors.white),
        ],
      ),
    );
  }
}

/// Today in two numbers: the stars and the finished activities.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.stars, required this.doneActivities});

  final int stars;
  final int doneActivities;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    return ParentCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'النهارده',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _NumberTile(
                  value: stars,
                  label: 'نجوم',
                  icon: Icons.star_rounded,
                  iconColor: AppColors.reward,
                  labelColor: AppColors.onReward,
                  color: AppColors.rewardSoft,
                ),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: _NumberTile(
                  value: doneActivities,
                  label: 'أنشطة خلصت',
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.success,
                  labelColor: AppColors.mutedText,
                  color: AppColors.background,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.labelColor,
    required this.color,
  });

  final int value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color labelColor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: const TextStyle(
              fontFamily: AppFonts.display,
              fontSize: 30,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: labelColor),
          ),
        ],
      ),
    );
  }
}

/// One section of the app: its drawing, what it teaches, and how much of it
/// the child finished.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final HomeSection section;
  final int done;
  final int total;
  final VoidCallback? onTap;

  static const double _artBox = 84;
  static const double _barHeight = 8;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (title, description, art) = switch (section) {
      HomeSection.communication => (
        'التواصل',
        'أقول وأفهم',
        SectionArtKind.communication,
      ),
      HomeSection.dailyRoutine => (
        'الروتين اليومي',
        'يومي خطوة بخطوة',
        SectionArtKind.routine,
      ),
      HomeSection.socialSituations => (
        'المواقف الاجتماعية',
        'ألعب مع الناس',
        SectionArtKind.social,
      ),
    };

    return ParentCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SoftIconBox(
            size: _artBox,
            child: SectionArt(art, size: _artBox - 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    height: 1.3,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(_barHeight),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : done / total,
                          minHeight: _barHeight,
                          backgroundColor: AppColors.track,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$done من $total',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_left_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}

/// Four small cards: sessions, home questions, the monthly report and the
/// child's details.
class _FollowUpGrid extends StatelessWidget {
  const _FollowUpGrid({
    required this.lastSessionNote,
    required this.onFollowUpTap,
    required this.onChildTap,
  });

  final String lastSessionNote;
  final VoidCallback onFollowUpTap;
  final VoidCallback onChildTap;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _FollowUpTile(
        title: FollowUpTexts.sessionsTitle,
        note: lastSessionNote,
        icon: Icons.assignment_outlined,
        onTap: onFollowUpTap,
      ),
      _FollowUpTile(
        title: QuestionnaireTexts.sectionTitle,
        note: 'أسئلة كل شهر',
        icon: Icons.checklist_rounded,
        onTap: onFollowUpTap,
      ),
      _FollowUpTile(
        title: FollowUpTexts.reportTitle,
        note: 'النجوم والتقدّم في الشهر',
        icon: Icons.bar_chart_rounded,
        onTap: onFollowUpTap,
      ),
      _FollowUpTile(
        title: 'بيانات طفلي',
        note: 'الاسم والنوع',
        icon: Icons.face_outlined,
        onTap: onChildTap,
      ),
    ];

    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += 2) ...[
          if (row > 0) const SizedBox(height: _gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[row]),
                const SizedBox(width: _gap),
                Expanded(child: tiles[row + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FollowUpTile extends StatelessWidget {
  const _FollowUpTile({
    required this.title,
    required this.note,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String note;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ParentCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SoftIconBox(
            size: 44,
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: textTheme.bodySmall?.copyWith(
              height: 1.5,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
