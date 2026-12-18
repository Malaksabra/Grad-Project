import 'dart:async';

import 'speech_service.dart';

/// Calls mama out loud, again and again until she comes (requirement 6.2).
///
/// It uses the phone's speech until the team's recordings are ready.
class MamaCall {
  MamaCall({required this.speechService, required this.message});

  final SpeechService speechService;
  final String message;

  /// Long enough to hear the whole call and then a quiet moment, so the
  /// sound does not upset the child (15.4).
  static const Duration repeatEvery = Duration(seconds: 10);

  Timer? _timer;

  void start() {
    speechService.speak(message);
    _repeat();
  }

  /// Says something else to the child now, and calls mama again after a full
  /// wait, so the call does not cut it off.
  void sayInstead(String text) {
    speechService.speak(text);
    _repeat();
  }

  void stop() {
    _timer?.cancel();
    speechService.stop();
  }

  void _repeat() {
    _timer?.cancel();
    _timer = Timer.periodic(repeatEvery, (_) => speechService.speak(message));
  }
}
