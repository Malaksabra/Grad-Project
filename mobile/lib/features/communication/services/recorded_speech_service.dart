import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../child_profile/current_child.dart';
import '../../child_profile/models/child_profile.dart';
import 'flutter_tts_speech_service.dart';
import 'speech_service.dart';

/// Plays a clip recorded in our own Egyptian Arabic voices for each
/// sentence. A sentence with no clip yet is read by the phone's
/// text-to-speech instead. A text of several lines is several sentences,
/// said one after the other.
///
/// The clips are in a boy's voice, so they play only when the child is a boy.
/// The girl's voice is not recorded yet: a girl hears text-to-speech.
///
/// The clips live in assets/audio/speech/. manifest.json there maps each
/// sentence, exactly as the app writes it, to its file name. To record
/// clips, run tool/voice_recorder/server.py.
class RecordedSpeechService implements SpeechService {
  RecordedSpeechService({SpeechService? fallback})
    : _fallback = fallback ?? FlutterTtsSpeechService() {
    _player.onPlayerComplete.listen((_) => _endClip());
  }

  static const String manifestPath = 'assets/audio/speech/manifest.json';

  // AssetSource paths start inside the assets folder.
  static const String _clipFolder = 'audio/speech/';

  final SpeechService _fallback;
  final AudioPlayer _player = AudioPlayer();
  Future<Map<String, String>>? _clips;

  // Goes up with every speak and stop, so an older text knows to end.
  int _turn = 0;
  Completer<void>? _clipEnd;

  @override
  Future<void> speak(String text) async {
    final turn = ++_turn;
    await _silence();
    for (final line in text.split('\n')) {
      final clip = await clipFor(line, CurrentChild.instance.value);
      if (turn != _turn) return;
      await (clip == null ? _readWithPhone(line) : _playClip(clip, line));
      if (turn != _turn) return;
    }
  }

  Future<void> _readWithPhone(String line) {
    if (kDebugMode) debugPrint('Speech: no clip, text-to-speech: "$line"');
    return _fallback.speak(line);
  }

  /// Ends when the clip does, or when it is stopped.
  Future<void> _playClip(String clip, String line) async {
    if (kDebugMode) debugPrint('Speech: clip $clip: "$line"');
    final end = _clipEnd = Completer<void>();
    await _player.play(AssetSource('$_clipFolder$clip'));
    await end.future;
  }

  void _endClip() {
    final end = _clipEnd;
    if (end != null && !end.isCompleted) end.complete();
  }

  @override
  Future<void> stop() {
    _turn++;
    return _silence();
  }

  Future<void> _silence() async {
    _endClip();
    await _player.stop();
    await _fallback.stop();
  }

  /// Stops and frees the sound player. Call it once, when the page closes.
  Future<void> dispose() async {
    _turn++;
    _endClip();
    await _player.dispose();
    await _fallback.stop();
  }

  /// The recorded file for [text] in [child]'s voice, or null if there is
  /// none and the phone should read it.
  @visibleForTesting
  Future<String?> clipFor(String text, ChildProfile? child) async {
    if (child?.gender != ChildGender.boy) return null;
    final clips = await (_clips ??= _readManifest());
    return clips[text];
  }

  static Future<Map<String, String>> _readManifest() async {
    try {
      final json = await rootBundle.loadString(manifestPath);
      return Map<String, String>.from(jsonDecode(json) as Map);
    } on Exception {
      // No clips yet: every sentence uses text-to-speech.
      return const {};
    }
  }
}
