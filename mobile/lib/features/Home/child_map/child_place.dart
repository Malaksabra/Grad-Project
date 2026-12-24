import 'package:flutter/material.dart';

import '../../../shared/widgets/section_art.dart';
import '../../communication/screens/signs_screen.dart';
import '../../communication/screens/what_i_want_screen.dart';
import '../../daily_routines/routine_details_screen.dart';
import '../../daily_routines/self_reliance_categories_screen.dart';
import '../../games/screens/child_game_screen.dart';
import '../../social_situations/screens/social_situations_screen.dart';
import '../../stories/stories_texts.dart';

/// One activity inside a place.
class ChildActivity {
  const ChildActivity({
    required this.title,
    required this.art,
    required this.page,
  });

  final String title;
  final SectionArtKind art;
  final WidgetBuilder page;
}

/// The three places on the child's map. Each holds two activities, so the
/// child never chooses between more than three things. All of them are open
/// at any time, in any order.
enum ChildPlace {
  talking('أتكلم'),
  myDay('يومي'),
  playing('ألعب');

  const ChildPlace(this.title);

  final String title;

  List<ChildActivity> get activities => switch (this) {
    talking => [
      ChildActivity(
        title: 'أقول نفسي في إيه؟',
        art: SectionArtKind.needs,
        page: (_) => const WhatIWantScreen(),
      ),
      ChildActivity(
        title: 'الإشارات',
        art: SectionArtKind.signs,
        page: (_) => const SignsScreen(),
      ),
    ],
    myDay => [
      ChildActivity(
        title: 'الروتين اليومي',
        art: SectionArtKind.daySteps,
        page: (_) => const RoutineDetailsScreen(),
      ),
      ChildActivity(
        title: 'الاعتماد على النفس',
        art: SectionArtKind.selfReliance,
        page: (_) => const SelfRelianceCategoriesScreen(),
      ),
    ],
    playing => [
      ChildActivity(
        title: 'الألعاب',
        art: SectionArtKind.games,
        page: (_) => const ChildGameScreen(),
      ),
      ChildActivity(
        title: StoriesTexts.sectionTitle,
        art: SectionArtKind.stories,
        page: (context) => SocialSituationsScreen(
          title: StoriesTexts.sectionTitle,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    ],
  };
}
