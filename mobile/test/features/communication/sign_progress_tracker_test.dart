import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/communication/data/sign_progress_storage.dart';
import 'package:grad_project/features/communication/logic/sign_progress_tracker.dart';
import 'package:grad_project/features/communication/models/sign_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferencesSignProgressStorage storage;
  late DateTime now;
  late bool isPreview;
  late SignProgressTracker tracker;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = SharedPreferencesSignProgressStorage();
    now = DateTime(2026, 12, 19, 10);
    isPreview = false;
    tracker = SignProgressTracker(
      storage: storage,
      now: () => now,
      isParentPreview: () => isPreview,
    );
  });

  test('goes on from the same question on the same day', () async {
    await tracker.reach('smile', SignStep.reply, wrongOptions: {1});
    now = DateTime(2026, 12, 19, 20);

    final progress = await tracker.readToday();

    expect(progress?.situationId, 'smile');
    expect(progress?.step, SignStep.reply);
    expect(progress?.wrongOptions, {1});
  });

  test('starts from the beginning on a new day', () async {
    await tracker.reach('smile', SignStep.reply);
    now = DateTime(2026, 12, 20);

    expect(await tracker.readToday(), isNull);
  });

  test('starts from the beginning after everything was finished', () async {
    await tracker.completeAll('thumbs_up');

    expect(await tracker.readToday(), isNull);
  });

  test('saves whether the answer was right on the first try', () async {
    await tracker.recordAnswer('wave', SignStep.meaning, isFirstTry: true);
    await tracker.recordAnswer('wave', SignStep.reply, isFirstTry: false);

    final answers = await storage.readAnswers();

    expect(answers.map((a) => a.situationId), ['wave', 'wave']);
    expect(answers.map((a) => a.question), [SignStep.meaning, SignStep.reply]);
    expect(answers.map((a) => a.isFirstTry), [true, false]);
    expect(answers.first.day, '2026-12-19');
  });

  test("saves and resumes nothing in the parents' preview", () async {
    await tracker.reach('smile', SignStep.reply);
    isPreview = true;
    expect(await tracker.readToday(), isNull);

    await tracker.reach('wait', SignStep.result);
    await tracker.recordAnswer('wait', SignStep.reply, isFirstTry: true);
    isPreview = false;

    expect((await tracker.readToday())?.situationId, 'smile');
    expect(await storage.readAnswers(), isEmpty);
  });

  test('damaged data does not stop the child', () async {
    SharedPreferences.setMockInitialValues({
      'sign_progress_v1': 'not json',
      'sign_answers_v1': ['not json'],
    });

    expect(await tracker.readToday(), isNull);
    expect(await storage.readAnswers(), isEmpty);
  });
}
