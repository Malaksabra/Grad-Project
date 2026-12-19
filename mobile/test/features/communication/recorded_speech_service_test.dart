import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';
import 'package:grad_project/features/communication/services/recorded_speech_service.dart';
import 'package:grad_project/features/communication/services/speech_service.dart';
import 'package:grad_project/features/communication/spoken_phrases.dart';

/// Speaks until [finish] or [stop], like the phone's voice.
class _PhoneVoice implements SpeechService {
  final List<String> spoken = [];
  Completer<void>? _end;

  void finish() {
    final end = _end;
    if (end != null && !end.isCompleted) end.complete();
  }

  @override
  Future<void> speak(String text) {
    spoken.add(text);
    return (_end = Completer<void>()).future;
  }

  @override
  Future<void> stop() async => finish();
}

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

  // Changed or added after the recording day. The phone reads these until
  // they are recorded; then take them off this list.
  const waitingForRecording = {
    'دوس على الكارت اللي عايزه، وبعدين دوس قول.',
    'برافو! جملة جميلة.',
    'ماما!',
    'نتنفس بالراحة مع الدبدوب: ناخد نفس طويل، ونطلّعه بالراحة.',
    'صاحبك افتكر إنك مش شايفه، وزعل شوية.',
    'صاحبك استنى الرد، وزعل شوية.',
    'صاحبك اتفاجئ من الصوت العالي، وزعل شوية.',
    'صاحبك فضل لوحده، وزعل شوية.',
    'ماما مش عارفة تسمع التليفون.',
    'ماما لسه بتتكلم، ومش هتعرف ترد دلوقتي.',
    'صاحبك كان بيقول حاجة حلوة، واستغرب.',
    'صاحبك بيدوّر عليك، ومش لاقيك.',
    'دراعي بيوجعني شوية',
    'دراعي بيوجعني متوسط',
    'دراعي بيوجعني كتير',
    'ضهري بيوجعني شوية',
    'ضهري بيوجعني متوسط',
    'ضهري بيوجعني كتير',
  };

  test('a boy hears a bundled clip for every recorded sentence', () async {
    const boy = ChildProfile(gender: ChildGender.boy);
    for (final phrase in spokenPhrases()) {
      final clip = await speech.clipFor(phrase, boy);
      if (waitingForRecording.contains(phrase)) {
        expect(clip, isNull, reason: 'Recorded: take it off the list: $phrase');
        continue;
      }
      expect(clip, isNotNull, reason: phrase);
      await rootBundle.load('assets/audio/speech/$clip');
    }
  });

  test('several lines are read one after the other', () async {
    final phone = _PhoneVoice();
    final speech = RecordedSpeechService(fallback: phone);

    final speaking = speech.speak('ماما!\nراسي');
    await pumpEventQueue();
    expect(phone.spoken, ['ماما!']);
    phone.finish();
    await pumpEventQueue();
    expect(phone.spoken, ['ماما!', 'راسي']);
    phone.finish();
    await speaking;
  });

  test('stop drops the lines that are left', () async {
    final phone = _PhoneVoice();
    final speech = RecordedSpeechService(fallback: phone);

    final speaking = speech.speak('ماما!\nراسي');
    await pumpEventQueue();
    await speech.stop();
    await speaking;
    expect(phone.spoken, ['ماما!']);
  });

  test('a girl never hears the boy', () async {
    const girl = ChildProfile(gender: ChildGender.girl);
    for (final phrase in spokenPhrases()) {
      expect(await speech.clipFor(phrase, girl), isNull);
    }
  });
}
