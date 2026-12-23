import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../app_shell.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../features/communication/screens/signs_screen.dart';
import '../../features/communication/screens/what_i_want_screen.dart';
import '../../features/daily_routines/routine_details_screen.dart';
import '../../features/daily_routines/self_reliance_categories_screen.dart';
import '../../features/games/screens/child_game_screen.dart';
import '../../features/social_situations/screens/social_situations_screen.dart';
import '../../features/stories/stories_texts.dart';
import '../child_profile/character/child_friend.dart';
import '../child_profile/child_profile_texts.dart';
import '../child_profile/current_child.dart';
import '../parent_lock/parent_lock.dart';

/// One circle of the child's wheel.
class _WheelSection {
  const _WheelSection({
    required this.title,
    required this.icon,
    required this.hue,
    required this.page,
  });

  final String title;
  final IconData icon;
  final SectionHue hue;
  final WidgetBuilder page;
}

/// The child's page: six calm circles around the turtle, always in the same
/// place, so the child learns where each one is.
class ChildDashboardScreen extends StatelessWidget {
  const ChildDashboardScreen({super.key});

  static const double _padding = 20;

  @override
  Widget build(BuildContext context) {
    // In order around the wheel, starting at the top and going right.
    final sections = [
      _WheelSection(
        title: 'أقول نفسي في إيه؟',
        icon: Icons.chat_bubble_rounded,
        hue: SectionHue.communication,
        page: (_) => const WhatIWantScreen(),
      ),
      _WheelSection(
        title: 'الروتين اليومي',
        icon: Icons.watch_later_rounded,
        hue: SectionHue.dailyRoutine,
        page: (_) => const RoutineDetailsScreen(),
      ),
      _WheelSection(
        title: 'الاعتماد على النفس',
        icon: Icons.checkroom_rounded,
        hue: SectionHue.selfReliance,
        page: (_) => const SelfRelianceCategoriesScreen(),
      ),
      _WheelSection(
        title: StoriesTexts.sectionTitle,
        icon: Icons.menu_book_rounded,
        hue: SectionHue.stories,
        page: (pageContext) => SocialSituationsScreen(
          title: StoriesTexts.sectionTitle,
          onBack: () => Navigator.of(pageContext).pop(),
        ),
      ),
      _WheelSection(
        title: 'الإشارات',
        icon: Icons.sign_language_rounded,
        hue: SectionHue.signs,
        page: (_) => const SignsScreen(),
      ),
      _WheelSection(
        title: 'الألعاب',
        icon: Icons.sports_esports_rounded,
        hue: SectionHue.games,
        page: (_) => const ChildGameScreen(),
      ),
    ];

    // The small tab on the side opens the parents' area through the lock.
    return ParentAccessEdge(
      onUnlocked: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(_padding),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - _padding * 2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  // The wheel sits in the middle of the free space.
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Expanded(child: _Greeting()),
                        SizedBox(width: 12),
                        _StarsLabel(),
                      ],
                    ),
                    _SectionWheel(sections: sections),
                    const SizedBox(height: _padding * 2),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  static const double _fontSize = 30;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: CurrentChild.instance,
      builder: (context, child, _) => Text(
        ChildProfileTexts.greeting(child),
        style: const TextStyle(
          fontFamily: AppFonts.display,
          fontSize: _fontSize,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
      ),
    );
  }
}

/// Lays the six circles around the turtle in the middle.
class _SectionWheel extends StatelessWidget {
  const _SectionWheel({required this.sections});

  final List<_WheelSection> sections;

  static const double _minCircle = 64;
  static const double _maxCircle = 110;
  static const double _labelGap = 6;
  static const double _labelLineHeight = 21;
  static const double _labelExtraWidth = 24;
  static const double _hubShare = 1.12;
  static const double _breathing = 26;
  static const double _heightShare = 0.52;

  // cos(30°): how far right the side circles sit.
  static const double _sideShare = 0.866;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // The biggest circle whose side labels still clear the bottom and
        // top circles.
        final widest =
            (width * _sideShare / 2 -
                (1 + _sideShare) * _labelExtraWidth / 2 -
                _labelGap) /
            (0.5 + (1 + _sideShare) / 2);
        final circle = widest.clamp(_minCircle, _maxCircle);
        final labelHeight =
            MediaQuery.textScalerOf(context).scale(_labelLineHeight) * 2;
        final itemWidth = circle + _labelExtraWidth;
        final hub = circle * _hubShare;

        // Far enough apart that the labels never touch the middle circle.
        final radiusY = math.max(
          circle / 2 + _labelGap + labelHeight + hub / 2 + _breathing,
          width * _heightShare,
        );
        final radiusX = width / 2 - itemWidth / 2;
        final centerX = width / 2;
        final centerY = radiusY + circle / 2;
        final height = centerY + radiusY + circle / 2 + _labelGap + labelHeight;

        return SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned(
                left: centerX - hub / 2,
                top: centerY - hub / 2,
                child: _FriendHub(size: hub),
              ),
              for (var i = 0; i < sections.length; i++)
                Positioned(
                  left:
                      centerX +
                      radiusX * math.cos(_angle(i, sections.length)) -
                      itemWidth / 2,
                  top:
                      centerY +
                      radiusY * math.sin(_angle(i, sections.length)) -
                      circle / 2,
                  width: itemWidth,
                  child: _WheelButton(
                    section: sections[i],
                    circleSize: circle,
                    labelGap: _labelGap,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // The first circle is at the top; the rest follow to the right.
  static double _angle(int index, int count) =>
      -math.pi / 2 + index * 2 * math.pi / count;
}

class _WheelButton extends StatelessWidget {
  const _WheelButton({
    required this.section,
    required this.circleSize,
    required this.labelGap,
  });

  final _WheelSection section;
  final double circleSize;
  final double labelGap;

  static const double _ringWidth = 3;
  static const double _shadowDepth = 4;
  static const double _iconShare = 0.48;
  static const double _labelSize = 15;

  @override
  Widget build(BuildContext context) {
    final hue = section.hue;
    return Semantics(
      button: true,
      label: section.title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: section.page)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                color: hue.fill,
                shape: BoxShape.circle,
                border: Border.all(color: hue.ring, width: _ringWidth),
                boxShadow: [
                  BoxShadow(
                    color: hue.ring,
                    offset: const Offset(0, _shadowDepth),
                  ),
                ],
              ),
              child: Icon(
                section.icon,
                size: circleSize * _iconShare,
                color: hue.ink,
              ),
            ),
            SizedBox(height: labelGap),
            Text(
              section.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: _labelSize,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The middle of the wheel: the child's friend in the app.
class _FriendHub extends StatelessWidget {
  const _FriendHub({required this.size});

  final double size;

  static const double _borderWidth = 2;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primaryRing, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ChildFriendFace(size: size - _borderWidth * 2, hasRing: false),
    );
  }
}

/// How many stars the child has, on a small warm label.
class _StarsLabel extends StatelessWidget {
  const _StarsLabel();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: StarsManager.instance,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.rewardSoft,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.reward, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 26, color: AppColors.reward),
            const SizedBox(width: 6),
            Text(
              '${StarsManager.instance.totalStars}',
              style: const TextStyle(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: AppColors.onReward,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
