import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays the recorded voices that ship inside the app (requirement 20.3).
///
/// The screens only know this interface, so the player can change later
/// without touching them (21.3).
abstract interface class AudioService {
  /// Plays the asset at [assetPath], like `assets/audio/stories/a.mp3`, and
  /// stops whatever was playing. Returns false when it cannot be played,
  /// for example when the file is missing.
  Future<bool> play(String assetPath);

  /// Plays the asset like [play] and waits until it ends. Returns true when
  /// it was heard to the end, and false when it could not play or was
  /// stopped before its end.
  Future<bool> playToEnd(String assetPath);

  Future<void> stop();

  /// Stops and frees the player. Call it when the screen closes (18.3).
  Future<void> dispose();
}

/// Plays assets with the audioplayers package.
class AssetAudioService implements AudioService {
  static const String _assetsFolder = 'assets/';

  // Made on the first play, so screens with no recorded voice yet never
  // start a player.
  AudioPlayer? _player;

  @override
  Future<bool> play(String assetPath) async {
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      // AssetSource adds "assets/" by itself.
      final path = assetPath.startsWith(_assetsFolder)
          ? assetPath.substring(_assetsFolder.length)
          : assetPath;
      await player.play(AssetSource(path));
      return true;
    } on Object catch (error) {
      debugPrint('Audio could not be played ($assetPath): $error');
      return false;
    }
  }

  @override
  Future<bool> playToEnd(String assetPath) async {
    if (!await play(assetPath)) return false;
    final player = _player;
    if (player == null) return false;
    try {
      return await Future.any([
        player.onPlayerComplete.first.then((_) => true),
        player.onPlayerStateChanged
            .firstWhere(
              (state) =>
                  state == PlayerState.stopped || state == PlayerState.disposed,
            )
            .then((_) => false),
      ]);
    } on Object {
      // The player was freed while waiting.
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player?.stop();
    } on Object {
      // Nothing is playing.
    }
  }

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } on Object {
      // Already freed.
    }
  }
}
