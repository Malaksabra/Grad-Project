import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/daily_routines/data/routine_progress_storage.dart';
import 'package:grad_project/features/daily_routines/generic_routine_active_screen.dart';
import 'package:grad_project/features/daily_routines/generic_routine_list_screen.dart';
import 'package:grad_project/features/daily_routines/logic/routine_day_progress.dart';
import 'package:grad_project/features/daily_routines/routine_model.dart';
import 'package:grad_project/features/daily_routines/self_reliance_active_screen.dart';

class FakeSpeech implements SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

class MemoryStorage implements RoutineProgressStorage {
  MemoryStorage([RoutineDayProgress? start])
      : saved = start ?? RoutineDayProgress.today();

  RoutineDayProgress saved;

  @override
  Future<RoutineDayProgress> readToday() async =>
      RoutineDayProgress.fromJson(saved.toJson());

  @override
  Future<void> write(RoutineDayProgress progress) async =>
      saved = RoutineDayProgress.fromJson(progress.toJson());
}

final testRoutine = RoutineData(
  id: 'bed',
  title: 'أرتّب سريري',
  totalTimeString: '0:30',
  icon: Icons.bed_rounded,
  steps: [
    RoutineStep(title: 'خطوة أولى', seconds: 10, iconData: Icons.star),
    RoutineStep(title: 'خطوة تانية', seconds: 10, iconData: Icons.star),
    RoutineStep(title: 'خطوة تالتة', seconds: 10, iconData: Icons.star),
  ],
);

const askWithTime = 'الوقت خلص. خلصت؟ ولا محتاج وقت كمان؟';

Future<void> seconds(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pump();
}

void bigScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeSpeech speech;
  late MemoryStorage storage;
  late RoutineDayProgress progress;

  setUp(() {
    speech = FakeSpeech();
    storage = MemoryStorage();
    progress = RoutineDayProgress.today();
  });

  Future<void> openStep(WidgetTester tester) async {
    bigScreen(tester);
    await tester.pumpWidget(MaterialApp(
      home: GenericRoutineActiveScreen(
        routine: testRoutine,
        progress: progress,
        storage: storage,
        speech: speech,
      ),
    ));
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  group('8.4 when the time of a step ends', () {
    testWidgets('asks aloud with two large buttons', (tester) async {
      await openStep(tester);
      expect(find.text('0:10'), findsOneWidget);
      await seconds(tester, 10);

      expect(speech.spoken, [askWithTime]);
      expect(find.text('وقت كمان (2)'), findsOneWidget);
      expect(find.text('خلصت'), findsOneWidget);
      for (final label in ['وقت كمان (2)', 'خلصت']) {
        final size = tester.getSize(find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ));
        expect(size.height, greaterThanOrEqualTo(64));
      }
      await close(tester);
    });

    testWidgets('"more time" adds one minute', (tester) async {
      await openStep(tester);
      await seconds(tester, 10);
      await tapText(tester, 'وقت كمان (2)');
      expect(find.text('1:00'), findsOneWidget);
      await seconds(tester, 1);
      expect(find.text('0:59'), findsOneWidget);
      await close(tester);
    });

    testWidgets('"more time" at most twice per step', (tester) async {
      await openStep(tester);
      await seconds(tester, 10);
      await tapText(tester, 'وقت كمان (2)');
      await seconds(tester, 60);
      await tapText(tester, 'وقت كمان (1)');
      await seconds(tester, 60);

      // Still two buttons, but "more time" cannot be pressed any more.
      final moreTime = tester.widget<ButtonStyleButton>(find.ancestor(
        of: find.text('وقت كمان'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ));
      expect(moreTime.onPressed, isNull);
      expect(find.text('خلصت'), findsOneWidget);
      expect(speech.spoken.last, 'الوقت خلص. خلصت؟');
      await close(tester);
    });

    testWidgets('no answer: asks again after 15 s, moves on after 15 more',
        (tester) async {
      await openStep(tester);
      await seconds(tester, 10);
      expect(speech.spoken, hasLength(1));

      await seconds(tester, 14);
      expect(speech.spoken, hasLength(1));
      await seconds(tester, 1);
      expect(speech.spoken, [askWithTime, askWithTime]);
      expect(find.text('خطوة أولى'), findsOneWidget);

      await seconds(tester, 15);
      expect(find.text('خطوة تانية'), findsOneWidget);
      expect(find.text('0:10'), findsOneWidget);
      expect(storage.saved.runOf('bed').currentStep, 1);
      // Skipped, not finished: it is not marked done in the list.
      expect(storage.saved.runOf('bed').doneSteps, isEmpty);
      await close(tester);
    });

    testWidgets('"I finished" moves to the next step', (tester) async {
      await openStep(tester);
      await seconds(tester, 10);
      await tapText(tester, 'خلصت');
      expect(find.text('خطوة تانية'), findsOneWidget);
      expect(storage.saved.runOf('bed').doneSteps, {0});
      await close(tester);
    });
  });

  group('8.5 pause, and the list of steps', () {
    testWidgets('the timer can be paused and resumed', (tester) async {
      await openStep(tester);
      await seconds(tester, 3);
      expect(find.text('0:07'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.pause_rounded));
      await seconds(tester, 5);
      expect(find.text('0:07'), findsOneWidget);
      expect(find.text('الوقت واقف ⏸'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_arrow_rounded));
      await seconds(tester, 2);
      expect(find.text('0:05'), findsOneWidget);
      await close(tester);
    });

    testWidgets('back to the list at any time; it marks the finished steps',
        (tester) async {
      bigScreen(tester);
      await tester.pumpWidget(MaterialApp(
        home: GenericRoutineListScreen(
          routine: testRoutine,
          storage: storage,
          speech: speech,
        ),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

      await tapText(tester, 'نبدأ');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      await tapText(tester, 'خلصت'); // step 1 finished
      await seconds(tester, 3); // step 2 started, not finished
      await tapText(tester, 'كل الخطوات');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(find.text('خطوات: أرتّب سريري'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('نكمّل'), findsOneWidget);
      expect(find.text('من الأول'), findsOneWidget);

      // Continue: back on step 2 with a new timer.
      await tapText(tester, 'نكمّل');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('خطوة 2 من 3'), findsOneWidget);
      expect(find.text('0:10'), findsOneWidget);
      await close(tester);
    });
  });

  group('4.4 finishing shows the shared balloons', () {
    final balloons = find.byKey(const ValueKey('reaction_balloons'));
    bool? result;

    setUp(() => result = null);

    // Opens [screen] over a first page, so its result can be read.
    Future<void> open(WidgetTester tester, Widget screen) async {
      bigScreen(tester);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await Navigator.push<bool>(
              context,
              MaterialPageRoute(builder: (_) => screen),
            ),
            child: const Text('open'),
          ),
        ),
      ));
      await tapText(tester, 'open');
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> finishRoutine(WidgetTester tester) async {
      await open(
        tester,
        GenericRoutineActiveScreen(
          routine: testRoutine,
          progress: progress,
          storage: storage,
          speech: speech,
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tapText(tester, 'خلصت');
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> finishSelfReliance(WidgetTester tester) async {
      await open(tester, SelfRelianceActiveScreen(routine: testRoutine));
      await tapText(tester, 'الخطوة التالية');
      await tapText(tester, 'الخطوة التالية');
      expect(balloons, findsNothing);
      await tapText(tester, 'خلصت كله!');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('a routine', (tester) async {
      await finishRoutine(tester);
      expect(balloons, findsOneWidget);
      expect(find.text('برافو عليك! 🎉'), findsOneWidget);

      // The balloons do not block the button.
      await tester.tap(find.text('حسناً'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('a self-reliance activity', (tester) async {
      await finishSelfReliance(tester);
      expect(balloons, findsOneWidget);

      await tester.tap(find.text('حسناً'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('the phone back button on the message keeps the star',
        (tester) async {
      await finishRoutine(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(result, isTrue);

      await finishSelfReliance(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });
}
