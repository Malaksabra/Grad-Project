import 'package:flutter/material.dart';

import '../../../shared/widgets/section_art.dart';
import '../../../shared/widgets/section_hero.dart';
import '../../../shared/widgets/section_top_bar.dart';

import '../../social_situations/widgets/activity_card.dart';
import '../../Home/home_progress.dart';
import '../communication_data.dart';
import '../communication_models.dart';
import '../communication_texts.dart';
import '../widgets/emoji_icon.dart';
import 'signs_screen.dart';
import 'what_i_want_screen.dart';

/// Home screen of the communication section.
class CommunicationScreen extends StatelessWidget {
  const CommunicationScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  static const double _screenPadding = 20;
  static const double _gap = 16;
  static const double _baseCardHeight = 220;

  @override
  Widget build(BuildContext context) {
    // Cards grow with the text size, so titles are never cut off.
    final cardHeight = MediaQuery.textScalerOf(context).scale(_baseCardHeight);

    return Scaffold(
      appBar: SectionAppBar(onBack: onBack),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(_screenPadding),
          children: [
            ListenableBuilder(
              listenable: HomeProgress.instance,
              builder: (context, _) => SectionHero(
                title: CommunicationTexts.sectionTitle,
                subtitle: CommunicationTexts.progress(
                  completed: HomeProgress.instance.completedOf(
                    HomeSection.communication,
                  ),
                  total: HomeProgress.instance.totalOf(
                    HomeSection.communication,
                  ),
                ),
                art: const SectionArt(SectionArtKind.communication),
                progress: HomeProgress.instance.shareOf(
                  HomeSection.communication,
                ),
              ),
            ),
            const SizedBox(height: _gap + 4),
            SizedBox(
              height: cardHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, activity)
                      in communicationActivities.indexed) ...[
                    if (index > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: ActivityCard(
                        title: activity.title,
                        icon: _iconOf(activity),
                        backgroundColor: activity.hue.background,
                        edgeColor: activity.hue.edge,
                        textColor: activity.hue.text,
                        onTap: () => _openActivity(context, activity),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The drawing of a card. A new card without one shows its emoji.
  Widget _iconOf(CommunicationActivity activity) => switch (activity.title) {
    CommunicationTexts.whatIWant => const SectionArt(SectionArtKind.needs),
    CommunicationTexts.signs => const SectionArt(SectionArtKind.signs),
    _ => EmojiIcon(emoji: activity.emoji),
  };

  /// Opens the page of a card. Each new page adds one line to this switch.
  void _openActivity(BuildContext context, CommunicationActivity activity) {
    final Widget? screen = switch (activity.title) {
      CommunicationTexts.whatIWant => const WhatIWantScreen(),
      CommunicationTexts.signs => const SignsScreen(),
      _ => null,
    };
    if (screen == null) return;

    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
