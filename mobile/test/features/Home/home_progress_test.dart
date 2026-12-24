import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'package:grad_project/features/Home/home_progress.dart';
import 'package:grad_project/features/Home/home_screen.dart';
import 'package:grad_project/features/communication/screens/communication_screen.dart';
import 'package:grad_project/features/daily_routines/daily_routines_screen.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final stars = StarsManager.instance;
  final progress = HomeProgress.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await stars.init();
    progress.clear();
  });

  Future<void> finish(StarUnitType type, String id) =>
      stars.awardStarForUnit(type: type, unitId: id);

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(textDirection: TextDirection.rtl, child: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the home page shows what the child finished', (tester) async {
    await tester.runAsync(() async {
      await finish(StarUnitType.signSituation, 'sign_0');
      await finish(StarUnitType.routine, 'morning_0');
      await finish(StarUnitType.selfReliance, 'bed');
      await finish(StarUnitType.story, 'sharing');
      await finish(StarUnitType.game, 'memory_0');
      await StoryProgressTracker().completeStory('sharing');
      await progress.load();
    });
    await pumpPage(tester, const HomeScreen());

    expect(find.text('1 من 4'), findsOneWidget);
    expect(find.text('2 من 12'), findsOneWidget);
    expect(find.text('1 من 2'), findsOneWidget);
    // Stars and finished activities, the game included.
    expect(find.text('5'), findsNWidgets(2));
  });

  testWidgets('the pages inside show the same numbers at once', (tester) async {
    await pumpPage(tester, CommunicationScreen(onBack: () {}));
    expect(find.textContaining('خلّصت 0 من 4'), findsOneWidget);
    await finish(StarUnitType.signSituation, 'sign_0');
    await tester.pump();
    expect(find.textContaining('خلّصت 1 من 4'), findsOneWidget);

    await finish(StarUnitType.selfReliance, 'bed');
    await pumpPage(tester, DailyRoutinesScreen(onBack: () {}));
    expect(find.textContaining('أنجزت 1 من 12'), findsOneWidget);
  });

  test('doing the same activity again does not count twice', () async {
    await finish(StarUnitType.routine, 'morning_0');
    await finish(StarUnitType.routine, 'morning_0');
    expect(progress.completedOf(HomeSection.dailyRoutine), 1);
  });

  test('what the parents try does not count', () async {
    await stars.runWithoutStarsAsync(
      () => finish(StarUnitType.routine, 'morning_0'),
    );
    expect(progress.completedOf(HomeSection.dailyRoutine), 0);
  });

  test('a new day starts from zero and keeps the stars', () async {
    SharedPreferences.setMockInitialValues({
      'stars_total_v1': 3,
      'stars_claimed_date_v1': '2020-01-01',
      'stars_claimed_units_v1': ['routine:morning_0'],
      'stars_log_v1': [
        jsonEncode({'day': '2020-01-01', 'type': 'routine'}),
      ],
    });
    await stars.init();
    expect(stars.doneToday(), 0);
    expect(stars.totalStars, 3);
  });
}
