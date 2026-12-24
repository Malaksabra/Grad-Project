import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/Home/child_map/child_place.dart';
import 'package:grad_project/features/Home/child_map/place_art.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/parents_tour/parents_tour_pages.dart';
import 'package:grad_project/features/parents_tour/parents_tour_texts.dart';
import 'package:grad_project/features/parents_tour/screens/parents_tour_screen.dart';
import 'package:grad_project/features/parents_tour/then_parents_tour.dart';

void main() {
  tearDown(() => CurrentChild.instance.value = null);

  void useSmallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpTour(WidgetTester tester, {VoidCallback? onDone}) async {
    useSmallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ParentsTourScreen(onDone: onDone ?? () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.text(ParentsTourTexts.next));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the welcome page with no back button', (tester) async {
    await pumpTour(tester);

    expect(find.text(ParentsTourTexts.welcomeTitle), findsOneWidget);
    expect(find.text(ParentsTourTexts.back), findsNothing);
    expect(find.text(ParentsTourTexts.skip), findsOneWidget);
  });

  testWidgets('"next" and "back" move between the pages', (tester) async {
    await pumpTour(tester);

    await tapNext(tester);
    expect(find.text(ParentsTourTexts.childPageTitle.current), findsOneWidget);

    await tester.tap(find.text(ParentsTourTexts.back));
    await tester.pumpAndSettle();
    expect(find.text(ParentsTourTexts.welcomeTitle), findsOneWidget);
  });

  testWidgets('the child page shows a drawing of its places', (tester) async {
    await pumpTour(tester);

    await tapNext(tester);

    expect(find.byType(Image), findsNothing);
    expect(find.byType(PlaceArt), findsNWidgets(ChildPlace.values.length));
  });

  testWidgets('the last page shows the phone going to the boy', (tester) async {
    await pumpTour(tester);

    for (var page = 1; page < parentsTourPages().length; page++) {
      await tapNext(tester);
    }

    expect(find.byIcon(Icons.smartphone_rounded), findsOneWidget);
    expect(find.byIcon(Icons.boy_rounded), findsOneWidget);
  });

  testWidgets('the last page shows a girl for a girl', (tester) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    await pumpTour(tester);

    for (var page = 1; page < parentsTourPages().length; page++) {
      await tapNext(tester);
    }

    expect(find.byIcon(Icons.girl_rounded), findsOneWidget);
  });

  testWidgets('has a page about opening the parents area', (tester) async {
    await pumpTour(tester);

    await tapNext(tester);
    await tapNext(tester);

    expect(find.text(ParentsTourTexts.openParentsTitle), findsOneWidget);
  });

  testWidgets('the last page finishes the tour', (tester) async {
    var isDone = false;
    await pumpTour(tester, onDone: () => isDone = true);

    for (var page = 1; page < parentsTourPages().length; page++) {
      await tapNext(tester);
    }
    expect(find.text(ParentsTourTexts.readyTitle), findsOneWidget);
    // Hidden but kept in place, so the page does not move.
    expect(find.text(ParentsTourTexts.skip).hitTestable(), findsNothing);
    expect(isDone, isFalse);

    await tester.tap(find.text(ParentsTourTexts.start));
    await tester.pumpAndSettle();
    expect(isDone, isTrue);
  });

  testWidgets('"skip" finishes the tour from any page', (tester) async {
    var isDone = false;
    await pumpTour(tester, onDone: () => isDone = true);
    await tapNext(tester);

    await tester.tap(find.text(ParentsTourTexts.skip));
    await tester.pumpAndSettle();

    expect(isDone, isTrue);
  });

  testWidgets('uses the girl\'s words for a girl', (tester) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    await pumpTour(tester);

    await tapNext(tester);

    expect(
      find.text(ParentsTourTexts.childPageTitle.of(ChildGender.girl)),
      findsOneWidget,
    );
  });

  testWidgets('no page overflows when the text size is doubled', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpTour(tester);

    for (var page = 1; page < parentsTourPages().length; page++) {
      expect(tester.takeException(), isNull);
      await tapNext(tester);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('ThenParentsTour shows its page first, then the tour', (
    tester,
  ) async {
    var isDone = false;
    useSmallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ThenParentsTour(
          before: (next) => Scaffold(
            body: TextButton(onPressed: next, child: const Text('before')),
          ),
          onDone: () => isDone = true,
        ),
      ),
    );

    expect(find.byType(ParentsTourScreen), findsNothing);
    await tester.tap(find.text('before'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentsTourScreen), findsOneWidget);
    expect(isDone, isFalse);

    await tester.tap(find.text(ParentsTourTexts.skip));
    await tester.pumpAndSettle();
    expect(isDone, isTrue);
  });
}
