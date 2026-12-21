import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/app.dart';
import 'package:grad_project/features/Home/child_dashboard_screen.dart';
import 'package:grad_project/features/Home/home_screen.dart';
import 'package:grad_project/features/child_follow_up/logic/home_questionnaires.dart';
import 'package:grad_project/features/child_follow_up/models/home_questionnaire.dart';
import 'package:grad_project/features/child_follow_up/questionnaire_texts.dart';
import 'package:grad_project/features/child_follow_up/screens/home_questionnaire_screen.dart';
import 'package:grad_project/features/child_follow_up/screens/questionnaire_invite_screen.dart';
import 'package:grad_project/features/child_profile/child_profile_texts.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/parent_lock.dart';
import 'package:grad_project/features/parents_tour/parents_tour_texts.dart';
import 'package:grad_project/features/parents_tour/screens/parents_tour_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../parent_lock/parent_lock_fakes.dart';

void main() {
  final saved = HomeQuestionnaires.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      FreshInstallGuard.installedFlagKey: true,
    });
    saved.clear();
  });
  tearDown(() {
    saved.clear();
    CurrentChild.instance.value = null;
  });

  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // The app with a PIN, up to the invitation after the child's questions.
  Future<ChildProfileStorage> pumpUntilInvite(WidgetTester tester) async {
    useSmallPhone(tester);
    final store = InMemoryKeyValueStore();
    await makeSetUpController(store: store);
    final storage = InMemoryChildProfileStorage();
    await tester.pumpWidget(
      App(
        parentLockServices: makeTestServices(store: store),
        childProfileStorage: storage,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ChildProfileTexts.start));
    await tester.pumpAndSettle();
    expect(find.text(QuestionnaireTexts.inviteTitle.girl), findsOneWidget);
    return storage;
  }

  // The parents' tour comes after the invitation on the first launch.
  Future<void> skipTour(WidgetTester tester) async {
    expect(find.byType(ParentsTourScreen), findsOneWidget);
    await tester.tap(find.text(ParentsTourTexts.skip));
    await tester.pumpAndSettle();
  }

  testWidgets('"later" opens the app without any answers', (tester) async {
    await pumpUntilInvite(tester);

    await tester.tap(find.text(QuestionnaireTexts.inviteLater));
    await tester.pumpAndSettle();
    await skipTour(tester);

    expect(find.byType(ChildDashboardScreen), findsOneWidget);
    expect(saved.questionnaires, isEmpty);
  });

  testWidgets('"now" opens the questions, then the app', (tester) async {
    await pumpUntilInvite(tester);

    await tester.tap(find.text(QuestionnaireTexts.inviteStart));
    await tester.pumpAndSettle();
    expect(find.byType(HomeQuestionnaireScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(QuestionnaireInviteScreen), findsNothing);
    await skipTour(tester);
    expect(find.byType(ChildDashboardScreen), findsOneWidget);
  });

  testWidgets('the invitation is not shown the next time', (tester) async {
    final storage = await pumpUntilInvite(tester);
    await tester.pumpWidget(const SizedBox());

    final store = InMemoryKeyValueStore();
    await makeSetUpController(store: store);
    await tester.pumpWidget(
      App(
        parentLockServices: makeTestServices(store: store),
        childProfileStorage: storage,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(QuestionnaireInviteScreen), findsNothing);
    expect(find.byType(ChildDashboardScreen), findsOneWidget);
  });

  testWidgets('the parents page reminds them until they answer', (
    tester,
  ) async {
    useSmallPhone(tester);
    await tester.pumpWidget(
      ParentLockScope(
        services: makeTestServices(store: InMemoryKeyValueStore()),
        child: const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final reminder = find.text(QuestionnaireTexts.reminder.current);
    await tester.ensureVisible(reminder);
    await tester.tap(reminder);
    await tester.pumpAndSettle();
    expect(find.byType(HomeQuestionnaireScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(reminder, findsOneWidget);

    await saved.save(
      HomeQuestionnaire(
        id: '1',
        month: DateTime(2026, 12),
        answeredOn: DateTime(2026, 12, 20),
        answers: const {HomeQuestion.focusTime: 1},
        changes: const {},
      ),
    );
    await tester.pumpAndSettle();
    expect(reminder, findsNothing);
  });

  testWidgets('the invitation fits a small phone with large text', (
    tester,
  ) async {
    useSmallPhone(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(home: QuestionnaireInviteScreen(onDone: () {})),
    );

    expect(tester.takeException(), isNull);
  });
}
