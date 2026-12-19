import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/social_situations/screens/social_situations_screen.dart';
import 'package:grad_project/features/social_situations/social_situations_texts.dart';
import 'package:grad_project/features/social_situations/widgets/activity_card.dart';
import 'package:grad_project/features/stories/question_stories/logic/story_progress_tracker.dart';
import 'package:grad_project/features/stories/question_stories/models/question_story_models.dart';
import 'package:grad_project/features/stories/question_stories/question_stories_texts.dart';
import 'package:grad_project/features/stories/question_stories/screens/coming_soon_screen.dart';
import 'package:grad_project/features/stories/stories_texts.dart';

import '../stories/question_stories/question_story_test_data.dart';

void main() {
  late InMemoryStoryProgressStorage storage;

  setUp(() {
    storage = InMemoryStoryProgressStorage();
    CurrentChild.instance.value = null;
  });
  tearDown(() => CurrentChild.instance.value = null);

  // A phone-sized screen, so the layout is tested like on a real device.
  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    FakeStoryRepository? repository,
  }) async {
    useSmallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: SocialSituationsScreen(
          onBack: () {},
          repository: repository ?? FakeStoryRepository(sampleLibrary),
          tracker: StoryProgressTracker(
            storage: storage,
            isParentPreview: () => false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows a card for every story in the file', (tester) async {
    await pumpScreen(tester);

    expect(find.text(SocialSituationsTexts.sectionTitle), findsOneWidget);
    expect(find.byType(ActivityCard), findsNWidgets(2));
    expect(find.text('Coming story'), findsOneWidget);
    expect(find.text('sample'), findsOneWidget);
  });

  testWidgets('a story added to the file shows up with no code change', (
    tester,
  ) async {
    final library = QuestionStoryLibrary(
      myStoryTitle: sampleMyStoryTitle,
      myStoryButton: sampleMyStoryTitle,
      stories: [
        ...sampleLibrary.stories,
        const QuestionStory(
          id: 'new',
          title: 'New story',
          status: QuestionStoryStatus.placeholder,
          pages: [],
        ),
      ],
    );

    await pumpScreen(tester, repository: FakeStoryRepository(library));

    expect(find.text('New story'), findsOneWidget);
  });

  testWidgets('a story with no content opens "coming soon" (9.2)', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Coming story'));
    await tester.pumpAndSettle();

    expect(find.byType(ComingSoonScreen), findsOneWidget);
    expect(find.text(StoriesTexts.comingSoonTitle), findsOneWidget);

    await tester.tap(find.text(StoriesTexts.back));
    await tester.pumpAndSettle();
    expect(find.byType(ComingSoonScreen), findsNothing);
    expect(storage.progress, isEmpty);
  });

  testWidgets('shows how many ready stories the child finished', (
    tester,
  ) async {
    storage.completed.add('sample');

    await pumpScreen(tester);

    expect(
      find.text(SocialSituationsTexts.progress(completed: 1, total: 1)),
      findsOneWidget,
    );
  });

  testWidgets('shows a short message when the stories cannot load', (
    tester,
  ) async {
    await pumpScreen(tester, repository: FakeStoryRepository(null));

    expect(find.text(QuestionStoriesTexts.loadError), findsOneWidget);
  });

  testWidgets('the stories use the wording of the child gender (3.2)', (
    tester,
  ) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    final repository = FakeStoryRepository(sampleLibrary);

    await pumpScreen(tester, repository: repository);

    expect(repository.requestedGender, ChildGender.girl);
  });

  testWidgets('a new gender in the settings reloads the open page', (
    tester,
  ) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.boy);
    final repository = FakeStoryRepository(sampleLibrary);
    await pumpScreen(tester, repository: repository);
    expect(repository.requestedGender, ChildGender.boy);

    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    await tester.pumpAndSettle();

    expect(repository.requestedGender, ChildGender.girl);
  });

  testWidgets('does not overflow when the text size is doubled', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester);

    // Any layout overflow makes the test fail on its own.
    expect(tester.takeException(), isNull);
  });
}
