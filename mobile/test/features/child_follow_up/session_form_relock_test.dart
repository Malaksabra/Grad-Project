import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_follow_up/follow_up_texts.dart';
import 'package:grad_project/features/child_follow_up/logic/session_evaluations.dart';
import 'package:grad_project/features/child_follow_up/models/session_evaluation.dart';
import 'package:grad_project/features/child_follow_up/screens/child_follow_up_screen.dart';
import 'package:grad_project/features/child_follow_up/screens/session_evaluation_screen.dart';
import 'package:grad_project/features/parent_lock/data/fresh_install_guard.dart';
import 'package:grad_project/features/parent_lock/parent_lock.dart';
import 'package:grad_project/features/parent_lock/parent_lock_texts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../parent_lock/parent_lock_fakes.dart';

/// The parents' lock after the evaluation form (requirement 12.2).
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      FreshInstallGuard.installedFlagKey: true,
    });
    SessionEvaluations.instance.clear();
  });
  tearDown(SessionEvaluations.instance.clear);

  final followUpPage = find.byType(ChildFollowUpScreen);
  final form = find.byType(SessionEvaluationScreen);
  final lock = find.byType(ParentRelockScreen);
  final pinSheet = find.text(ParentLockTexts.unlockHint);

  // The child's page, with the follow-up page open over it.
  Future<void> pumpFollowUp(
    WidgetTester tester, {
    FakeBiometrics? biometrics,
  }) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = InMemoryKeyValueStore();
    await makeSetUpController(store: store);
    await tester.pumpWidget(
      ParentLockScope(
        services: makeTestServices(
          store: store,
          biometrics: biometrics ?? FakeBiometrics(isOnPhone: false),
        ),
        child: const MaterialApp(home: Scaffold(body: Text('child page'))),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(builder: (_) => const ChildFollowUpScreen()),
        );
    await tester.pumpAndSettle();
  }

  Future<void> openNewForm(WidgetTester tester) async {
    await tester.tap(find.text(FollowUpTexts.addEvaluation));
    await tester.pumpAndSettle();
    expect(form, findsOneWidget);
  }

  Future<void> typePin(WidgetTester tester) async {
    for (final digit in '1234'.split('')) {
      await tester.tap(find.widgetWithText(FilledButton, digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('saving asks for the lock, then shows the parents area', (
    tester,
  ) async {
    await pumpFollowUp(tester);
    await openNewForm(tester);

    await tester.tap(find.text(SessionSkill.values.first.label).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(SkillRating.values.first.label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(FollowUpTexts.save));
    await tester.pumpAndSettle();

    expect(SessionEvaluations.instance.evaluations, hasLength(1));
    expect(form, findsNothing);
    expect(followUpPage, findsNothing);
    expect(pinSheet, findsOneWidget);

    await typePin(tester);
    expect(lock, findsNothing);
    expect(followUpPage, findsOneWidget);
  });

  testWidgets('the back arrow asks for the lock', (tester) async {
    await pumpFollowUp(tester);
    await openNewForm(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(followUpPage, findsNothing);
    expect(pinSheet, findsOneWidget);
    expect(SessionEvaluations.instance.evaluations, isEmpty);
  });

  testWidgets('dismissing the lock does not show the parents area', (
    tester,
  ) async {
    await pumpFollowUp(tester);
    await openNewForm(tester);
    // The phone's back button closes the form...
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pinSheet, findsOneWidget);

    // ...then the PIN sheet, and then does nothing.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(pinSheet, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(lock, findsOneWidget);
    expect(followUpPage, findsNothing);

    // The parents can ask for the lock again.
    await tester.tap(find.text(ParentLockTexts.relockOpen));
    await tester.pumpAndSettle();
    await typePin(tester);
    expect(followUpPage, findsOneWidget);
  });

  testWidgets('the lock page can go to the child page with no PIN', (
    tester,
  ) async {
    await pumpFollowUp(tester);
    await openNewForm(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text(ParentLockTexts.relockToChild));
    await tester.pumpAndSettle();

    expect(find.text('child page'), findsOneWidget);
    expect(find.byType(ChildFollowUpScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('the fingerprint opens it with no PIN', (tester) async {
    final biometrics = FakeBiometrics();
    await pumpFollowUp(tester, biometrics: biometrics);
    await openNewForm(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(biometrics.requests, 1);
    expect(followUpPage, findsOneWidget);
  });

  testWidgets('closing an old evaluation does not ask', (tester) async {
    await SessionEvaluations.instance.save(
      SessionEvaluation(
        id: '1',
        date: dateOnly(DateTime.now()),
        ratings: const {SessionSkill.expressingNeeds: SkillRating.improved},
      ),
    );
    await pumpFollowUp(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(form, findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(lock, findsNothing);
    expect(followUpPage, findsOneWidget);
  });
}
