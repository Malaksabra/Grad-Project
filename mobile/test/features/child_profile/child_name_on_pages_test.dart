import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/Home/child_dashboard_screen.dart';
import 'package:grad_project/features/Home/widgets/welcome_card.dart';
import 'package:grad_project/features/child_profile/child_profile_gate.dart';
import 'package:grad_project/features/child_profile/child_profile_texts.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';

void main() {
  tearDown(() => CurrentChild.instance.value = null);

  const boy = ChildProfile(gender: ChildGender.boy, name: 'بيتر');
  const girl = ChildProfile(gender: ChildGender.girl, name: 'ملك');

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(textDirection: TextDirection.rtl, child: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('without a name the greeting still fits the gender', () {
    expect(
      ChildProfileTexts.greeting(const ChildProfile(gender: ChildGender.boy)),
      'أهلاً يا بطل!',
    );
    expect(
      ChildProfileTexts.greeting(const ChildProfile(gender: ChildGender.girl)),
      'أهلاً يا بطلة!',
    );
  });

  testWidgets('the child page greets the saved child by name', (tester) async {
    await pumpPage(
      tester,
      ChildProfileGate(
        storage: InMemoryChildProfileStorage(boy),
        child: const ChildDashboardScreen(),
      ),
    );

    expect(find.textContaining('أهلاً يا بيتر!'), findsOneWidget);
  });

  testWidgets('the name shows right after the first-launch questions', (
    tester,
  ) async {
    await pumpPage(
      tester,
      ChildProfileGate(
        storage: InMemoryChildProfileStorage(),
        child: const ChildDashboardScreen(),
      ),
    );
    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ملك');
    await tester.tap(find.text(ChildProfileTexts.start));
    await tester.pumpAndSettle();

    expect(find.textContaining('أهلاً يا ملك!'), findsOneWidget);
  });

  testWidgets('the parents page greets the parents, not the child', (
    tester,
  ) async {
    CurrentChild.instance.value = boy;
    await pumpPage(tester, const Scaffold(body: WelcomeCard()));
    expect(find.text('أهلاً بيكم!'), findsOneWidget);
    expect(find.text('ده ملخّص يوم بيتر.'), findsOneWidget);

    CurrentChild.instance.value = girl;
    await tester.pump();
    expect(find.text('ده ملخّص يوم ملك.'), findsOneWidget);

    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    await tester.pump();
    expect(find.text('ده ملخّص يوم طفلتكم.'), findsOneWidget);
  });
}
