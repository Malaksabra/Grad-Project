import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/Home/widgets/child_details_button.dart';
import 'package:grad_project/features/Home/widgets/follow_up_cards.dart';
import 'package:grad_project/features/child_follow_up/follow_up_texts.dart';
import 'package:grad_project/features/child_follow_up/questionnaire_texts.dart';
import 'package:grad_project/features/child_follow_up/screens/child_at_home_screen.dart';
import 'package:grad_project/features/child_follow_up/screens/monthly_report_screen.dart';
import 'package:grad_project/features/child_follow_up/screens/sessions_screen.dart';
import 'package:grad_project/features/child_profile/child_profile_texts.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => CurrentChild.instance.value = null);

  Future<void> pumpWidgetPage(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Scaffold(body: Center(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (title, page) in const [
    (FollowUpTexts.sessionsTitle, SessionsScreen),
    (QuestionnaireTexts.sectionTitle, ChildAtHomeScreen),
    (FollowUpTexts.reportTitle, MonthlyReportScreen),
  ]) {
    testWidgets('the card "$title" opens its own page and back', (
      tester,
    ) async {
      await pumpWidgetPage(
        tester,
        const FollowUpCards(lastSessionNote: FollowUpTexts.noSessionsYet),
      );
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.byType(page), findsNothing);
      expect(find.byType(FollowUpCards), findsOneWidget);
    });
  }

  testWidgets("the child's picture opens only the child's details", (
    tester,
  ) async {
    CurrentChild.instance.value = const ChildProfile(
      gender: ChildGender.boy,
      name: 'بيتر',
    );
    await pumpWidgetPage(tester, const ChildDetailsButton());
    await tester.tap(find.byType(ChildDetailsButton));
    await tester.pumpAndSettle();
    expect(find.text('بيتر'), findsOneWidget);

    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.enterText(find.byType(TextField), 'ملك');
    await tester.tap(find.text(ChildProfileTexts.save));
    await tester.pumpAndSettle();

    expect(CurrentChild.instance.value?.name, 'ملك');
    expect(CurrentChild.instance.value?.gender, ChildGender.girl);
    expect(find.byType(ChildDetailsButton), findsOneWidget);
  });
}
