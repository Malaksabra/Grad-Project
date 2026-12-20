import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/child_follow_up/logic/home_questionnaires.dart';
import 'package:grad_project/features/child_follow_up/models/home_questionnaire.dart';
import 'package:grad_project/features/child_follow_up/questionnaire_texts.dart';
import 'package:grad_project/features/child_follow_up/screens/child_follow_up_screen.dart';
import 'package:grad_project/features/child_follow_up/screens/home_questionnaire_screen.dart';
import 'package:grad_project/features/child_follow_up/widgets/questionnaire_panel.dart';
import 'package:grad_project/features/child_follow_up/widgets/questionnaire_reminder.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final saved = HomeQuestionnaires.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saved.clear();
  });
  tearDown(() {
    saved.clear();
    CurrentChild.instance.value = null;
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(400, 1400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Gives every question of the page its answer at [level].
  Future<void> answerSkill(
    WidgetTester tester,
    HomeSkill skill, {
    int level = 1,
  }) async {
    final questions = skill.questions;
    final seen = <AnswerScale, int>{};
    for (final question in questions) {
      final place = seen.update(
        question.scale,
        (count) => count + 1,
        ifAbsent: () => 0,
      );
      await tapText(tester, find.text(question.scale.labels[level]).at(place));
    }
    final change = find.text(HomeChange.better.label);
    if (saved.questionnaires.isNotEmpty) {
      await tapText(tester, change);
    } else {
      expect(change, findsNothing);
    }
  }

  Future<void> answerAll(WidgetTester tester) async {
    for (final skill in HomeSkill.values) {
      expect(find.text(skill.label), findsOneWidget);
      await answerSkill(tester, skill);
      await tapText(tester, find.text(QuestionnaireTexts.next));
    }
    final favorite = find.text(AppActivity.games.label);
    if (saved.questionnaires.isNotEmpty) {
      await tapText(tester, favorite);
    } else {
      expect(favorite, findsNothing);
    }
    await tapText(tester, find.text(HomeSkill.socialSkills.label));
  }

  testWidgets('the first time saves the starting point', (tester) async {
    await pumpPage(tester, const ChildFollowUpScreen());
    expect(find.text(QuestionnaireTexts.sectionTitle), findsOneWidget);

    await tapText(tester, find.text(QuestionnaireTexts.start));
    await answerAll(tester);
    await tester.enterText(find.byType(TextField), '  بدأ يسلّم ');
    await tapText(tester, find.text(QuestionnaireTexts.save));

    final questionnaire = saved.questionnaires.single;
    expect(questionnaire.answers.keys, HomeQuestion.values);
    expect(questionnaire.changes, isEmpty);
    expect(questionnaire.favorite, isNull);
    expect(questionnaire.nextFocus, HomeSkill.socialSkills);
    expect(questionnaire.note, 'بدأ يسلّم');
    // Back on the follow-up page. It was just answered, so it is not asked
    // again.
    expect(find.text(QuestionnaireTexts.start), findsNothing);
    expect(
      find.textContaining(QuestionnaireTexts.startingPoint),
      findsOneWidget,
    );
  });

  testWidgets('a page must be answered before the next one', (tester) async {
    await pumpPage(tester, HomeQuestionnaireScreen(month: DateTime(2026, 12)));

    await tapText(tester, find.text(QuestionnaireTexts.next));
    expect(find.text(HomeSkill.values.first.label), findsOneWidget);

    await answerSkill(tester, HomeSkill.values.first);
    await tapText(tester, find.text(QuestionnaireTexts.next));
    expect(find.text(HomeSkill.values[1].label), findsOneWidget);

    // Going back keeps the answers.
    await tapText(tester, find.text(QuestionnaireTexts.back));
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
  });

  testWidgets('leaving in the middle asks first and saves nothing', (
    tester,
  ) async {
    await pumpPage(tester, const ChildFollowUpScreen());
    await tapText(tester, find.text(QuestionnaireTexts.start));
    await answerSkill(tester, HomeSkill.values.first);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, find.text(QuestionnaireTexts.stay));
    expect(find.byType(HomeQuestionnaireScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, find.text(QuestionnaireTexts.leave));
    expect(find.byType(HomeQuestionnaireScreen), findsNothing);
    expect(saved.questionnaires, isEmpty);
  });

  testWidgets('the questions speak about a girl as a girl', (tester) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);

    await pumpPage(tester, HomeQuestionnaireScreen(month: DateTime(2026, 12)));

    expect(find.text(HomeQuestion.asksForNeeds.text.girl), findsOneWidget);
    expect(find.text(HomeQuestion.asksForNeeds.text.boy), findsNothing);
  });

  HomeQuestionnaire answered(String id, DateTime day, int focusLevel) {
    return HomeQuestionnaire(
      id: id,
      month: DateTime(day.year, day.month),
      answeredOn: day,
      answers: {
        for (final question in HomeQuestion.values) question: 1,
        HomeQuestion.focusTime: focusLevel,
      },
      changes: {for (final skill in HomeSkill.values) skill: HomeChange.same},
      favorite: AppActivity.stories,
      nextFocus: HomeSkill.focusAndThinking,
    );
  }

  testWidgets('the answers show what changed, and can be edited', (
    tester,
  ) async {
    await saved.save(answered('1', DateTime(2026, 11, 28), 0));
    await saved.save(answered('2', DateTime(2026, 12, 28), 1));
    await pumpPage(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: QuestionnairePanel(today: DateTime(2026, 12, 29)),
        ),
      ),
      size: const Size(400, 2400),
    );

    await tester.tap(find.byIcon(Icons.chevron_right_rounded).first);
    await tester.pumpAndSettle();
    final labels = AnswerScale.focusTime.labels;
    expect(find.text(labels[1]), findsOneWidget);
    expect(find.text(QuestionnaireTexts.before(labels[0])), findsOneWidget);

    await tester.tap(find.byTooltip(QuestionnaireTexts.edit));
    await tester.pumpAndSettle();
    for (var page = 1; page < HomeSkill.values.length; page++) {
      await tapText(tester, find.text(QuestionnaireTexts.next));
    }
    await tapText(tester, find.text(labels[2]));
    await tapText(tester, find.text(QuestionnaireTexts.next));
    await tapText(tester, find.text(QuestionnaireTexts.save));

    expect(saved.questionnaires, hasLength(2));
    expect(saved.questionnaires.first.answers[HomeQuestion.focusTime], 2);
    expect(saved.questionnaires.first.answeredOn, DateTime(2026, 12, 28));
    expect(find.text(labels[2]), findsOneWidget);
  });

  testWidgets('after the first time it also asks about the app', (
    tester,
  ) async {
    await saved.save(answered('1', DateTime(2026, 11, 28), 0));
    await pumpPage(tester, HomeQuestionnaireScreen(month: DateTime(2026, 12)));

    await answerAll(tester);
    await tapText(tester, find.text(QuestionnaireTexts.save));

    final questionnaire = saved.questionnaires.first;
    expect(questionnaire.changes.keys, HomeSkill.values);
    expect(questionnaire.favorite, AppActivity.games);
  });

  testWidgets('it opens again at the end of the month', (tester) async {
    await saved.save(answered('1', DateTime(2026, 12, 10), 0));

    await pumpPage(
      tester,
      Scaffold(body: QuestionnairePanel(today: DateTime(2026, 12, 20))),
    );
    expect(find.text(QuestionnaireTexts.start), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpPage(
      tester,
      Scaffold(body: QuestionnairePanel(today: DateTime(2026, 12, 25))),
    );
    expect(find.text(QuestionnaireTexts.start), findsOneWidget);
  });

  testWidgets('the reminder comes back at the end of the month', (
    tester,
  ) async {
    await saved.save(answered('1', DateTime(2026, 12, 2), 0));
    final icon = find.byIcon(Icons.checklist_rounded);

    await pumpPage(
      tester,
      Scaffold(body: QuestionnaireReminder(today: DateTime(2026, 12, 24))),
    );
    expect(icon, findsNothing);

    await pumpPage(
      tester,
      Scaffold(body: QuestionnaireReminder(today: DateTime(2026, 12, 25))),
    );
    expect(find.textContaining('ديسمبر'), findsOneWidget);
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(find.byType(HomeQuestionnaireScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await saved.save(answered('2', DateTime(2026, 12, 25), 1));
    await tester.pumpAndSettle();
    expect(icon, findsNothing);
  });

  testWidgets('every page fits a small phone with large text', (tester) async {
    await saved.save(answered('1', DateTime(2026, 11, 28), 0));
    await pumpPage(
      tester,
      HomeQuestionnaireScreen(month: DateTime(2026, 12)),
      size: const Size(360, 640),
      textScale: 1.3,
    );

    // An overflow on any page fails the test.
    await answerAll(tester);

    expect(find.text(QuestionnaireTexts.lastPageTitle), findsOneWidget);
  });
}
