import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/child_profile_texts.dart';
import 'package:grad_project/features/child_profile/data/child_profile_storage.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/child_profile/widgets/child_profile_tile.dart';

void main() {
  Future<void> openTile(
    WidgetTester tester,
    ChildProfileStorage storage,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: ChildProfileTile(storage: storage)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the saved gender and name', (tester) async {
    await openTile(
      tester,
      InMemoryChildProfileStorage(
        const ChildProfile(gender: ChildGender.boy, name: 'أحمد'),
      ),
    );

    expect(find.text('${ChildProfileTexts.boy} · أحمد'), findsOneWidget);
  });

  testWidgets('editing opens the answers filled in and saves the change', (
    tester,
  ) async {
    final storage = InMemoryChildProfileStorage(
      const ChildProfile(gender: ChildGender.boy, name: 'أحمد'),
    );
    await openTile(tester, storage);

    await tester.tap(find.text(ChildProfileTexts.editTitle));
    await tester.pumpAndSettle();
    // Editing starts on the gender, already picked, with a back arrow.
    expect(find.text(ChildProfileTexts.genderQuestion), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    expect(find.text('أحمد'), findsOneWidget); // the old name is filled in
    expect(find.text(ChildProfileTexts.skip), findsNothing);

    await tester.enterText(find.byType(TextField), 'ملك');
    await tester.tap(find.text(ChildProfileTexts.save));
    await tester.pumpAndSettle();

    const expected = ChildProfile(gender: ChildGender.girl, name: 'ملك');
    expect(await storage.read(), expected);
    // Back on the settings, showing the new answers.
    expect(find.text('${ChildProfileTexts.girl} · ملك'), findsOneWidget);
  });

  testWidgets('clearing the name while editing removes it', (tester) async {
    final storage = InMemoryChildProfileStorage(
      const ChildProfile(gender: ChildGender.girl, name: 'ملك'),
    );
    await openTile(tester, storage);

    await tester.tap(find.text(ChildProfileTexts.editTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ChildProfileTexts.girl));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text(ChildProfileTexts.save));
    await tester.pumpAndSettle();

    expect(await storage.read(), const ChildProfile(gender: ChildGender.girl));
    expect(
      find.text('${ChildProfileTexts.girl} · ${ChildProfileTexts.noName}'),
      findsOneWidget,
    );
  });
}
