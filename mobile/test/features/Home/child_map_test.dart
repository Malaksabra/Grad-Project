import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/Home/child_map/child_map.dart';
import 'package:grad_project/features/Home/child_map/child_place.dart';
import 'package:grad_project/features/Home/child_map/child_place_screen.dart';

void main() {
  late List<ChildPlace> opened;

  setUp(() => opened = []);

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(360, 800),
    double textScale = 1,
    bool hasNoAnimations = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: hasNoAnimations,
          ),
          child: child!,
        ),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget map() => Scaffold(body: ChildMap(onArrived: opened.add));

  test('the child never chooses between more than three things', () {
    expect(ChildPlace.values, hasLength(3));
    for (final place in ChildPlace.values) {
      expect(place.activities, hasLength(2));
    }
  });

  testWidgets('every place is open at any time, in any order', (tester) async {
    await pumpPage(tester, map());

    const order = [
      ChildPlace.playing,
      ChildPlace.talking,
      ChildPlace.myDay,
      ChildPlace.myDay,
      ChildPlace.playing,
    ];
    for (final place in order) {
      await tester.tap(find.text(place.title));
      await tester.pumpAndSettle();
    }

    expect(opened, order);
  });

  testWidgets('a place opens in less than two seconds', (tester) async {
    await pumpPage(tester, map());

    await tester.tap(find.text(ChildPlace.playing.title));
    await tester.pump();
    expect(opened, isEmpty);
    await tester.pump(const Duration(milliseconds: 1600));

    expect(opened, [ChildPlace.playing]);
  });

  testWidgets('tapping another place on the way changes the way', (
    tester,
  ) async {
    await pumpPage(tester, map());

    await tester.tap(find.text(ChildPlace.playing.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(ChildPlace.talking.title));
    await tester.pumpAndSettle();

    expect(opened, [ChildPlace.talking]);
  });

  testWidgets('without animations the place opens right away', (tester) async {
    await pumpPage(tester, map(), hasNoAnimations: true);

    await tester.tap(find.text(ChildPlace.playing.title));

    expect(opened, [ChildPlace.playing]);
  });

  testWidgets('nothing opens over a page that came up during the walk', (
    tester,
  ) async {
    await pumpPage(tester, map());

    await tester.tap(find.text(ChildPlace.playing.title));
    await tester.pump();
    final context = tester.element(find.byType(ChildMap));
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });

  testWidgets('the places are buttons for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester, map());

    for (final place in ChildPlace.values) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(place.title)),
        matchesSemantics(
          label: place.title,
          isButton: true,
          hasTapAction: true,
        ),
      );
    }
    semantics.dispose();
  });

  for (final size in const [Size(320, 520), Size(800, 360), Size(900, 1200)]) {
    testWidgets('fits a $size screen with large text', (tester) async {
      await pumpPage(tester, map(), size: size, textScale: 2);
      final screen = Offset.zero & size;
      for (final place in ChildPlace.values) {
        final name = tester.getRect(find.text(place.title));
        expect(screen.contains(name.topLeft), isTrue);
        expect(screen.contains(name.bottomRight), isTrue);
      }

      for (final place in ChildPlace.values) {
        await pumpPage(
          tester,
          ChildPlaceScreen(place: place),
          size: size,
          textScale: 2,
        );
        expect(find.text(place.activities.first.title), findsOneWidget);
      }
    });
  }

  testWidgets('a place shows its two activities and goes back', (tester) async {
    await pumpPage(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: ChildMap(
            onArrived: (place) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChildPlaceScreen(place: place),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(ChildPlace.myDay.title));
    await tester.pumpAndSettle();
    expect(find.text('الروتين اليومي'), findsOneWidget);
    expect(find.text('الاعتماد على النفس'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(find.byType(ChildMap), findsOneWidget);
  });
}
