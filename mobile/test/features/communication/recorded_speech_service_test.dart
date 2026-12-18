import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/communication/services/recorded_speech_service.dart';
import 'package:grad_project/features/communication/spoken_phrases.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordedSpeechService speech;

  setUp(() {
    // The sound player talks to the phone as soon as it is made.
    for (final name in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
      'flutter_tts',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (_) async => null);
    }
    speech = RecordedSpeechService();
  });

  test('a boy hears a bundled clip for every sentence', () async {
    const boy = ChildProfile(gender: ChildGender.boy);
    for (final phrase in spokenPhrases()) {
      final clip = await speech.clipFor(phrase, boy);
      expect(clip, isNotNull, reason: phrase);
      await rootBundle.load('assets/audio/speech/$clip');
    }
  });

  test('a girl never hears the boy', () async {
    const girl = ChildProfile(gender: ChildGender.girl);
    for (final phrase in spokenPhrases()) {
      expect(await speech.clipFor(phrase, girl), isNull);
    }
  });
}
