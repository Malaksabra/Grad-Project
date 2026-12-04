import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/child_profile_texts.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/child_profile/screens/child_profile_setup_screen.dart';

void main() {
  late InMemoryChildProfileStorage storage;
  ChildProfile? done;

  Future<void> openScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    storage = InMemoryChildProfileStorage();
    done = null;
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ChildProfileSetupScreen(
            storage: storage,
            onDone: (profile) => done = profile,
          ),
        ),
      ),
    );
  }

  testWidgets('asks the gender first, with the age note', (tester) async {
    await openScreen(tester);

    expect(find.text(ChildProfileTexts.genderQuestion), findsOneWidget);
    expect(find.text(ChildProfileTexts.ageNote), findsOneWidget);
    expect(
      find.text(ChildProfileTexts.step(number: 1, total: 2)),
      findsOneWidget,
    );
    expect(find.text(ChildProfileTexts.nameQuestion), findsNothing);
  });

  testWidgets('picking a gender opens the name question', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();

    expect(find.text(ChildProfileTexts.nameQuestion), findsOneWidget);
    expect(
      find.text(ChildProfileTexts.step(number: 2, total: 2)),
      findsOneWidget,
    );
    expect(done, isNull);
  });

  testWidgets('saves the gender and the typed name', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(ChildProfileTexts.boy));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  أحمد  ');
    await tester.tap(find.text(ChildProfileTexts.start));
    await tester.pumpAndSettle();

    const expected = ChildProfile(gender: ChildGender.boy, name: 'أحمد');
    expect(await storage.read(), expected);
    expect(done, expected);
  });

  testWidgets('skipping saves the gender without a name', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ملك');
    await tester.tap(find.text(ChildProfileTexts.skip));
    await tester.pumpAndSettle();

    expect(await storage.read(), const ChildProfile(gender: ChildGender.girl));
  });

  testWidgets('an empty name counts as no name', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text(ChildProfileTexts.start));
    await tester.pumpAndSettle();

    expect((await storage.read())?.name, isNull);
  });

  testWidgets('back returns to the gender question', (tester) async {
    await openScreen(tester);

    await tester.tap(find.text(ChildProfileTexts.boy));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ChildProfileTexts.back));
    await tester.pumpAndSettle();

    expect(find.text(ChildProfileTexts.genderQuestion), findsOneWidget);
    expect(await storage.read(), isNull);
  });
}
