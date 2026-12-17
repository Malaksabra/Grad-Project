import 'package:flutter/material.dart';

import '../../../core/audio/audio_service.dart';
import '../stories_texts.dart';

/// The button that reads a sentence aloud with its recorded voice
/// (requirement 14.1).
///
/// While a voice is not recorded yet, or cannot be played, it shows a muted
/// sound icon next to the text instead (18.2), and the text stays.
class ReadAloudButton extends StatefulWidget {
  const ReadAloudButton({
    super.key,
    required this.audioPath,
    required this.audio,
    required this.color,
  });

  /// The recorded voice, or null until it is recorded.
  final String? audioPath;
  final AudioService audio;
  final Color color;

  /// Big enough for a child's finger (15.2).
  static const double size = 64;
  static const double _iconSize = 32;

  @override
  State<ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends State<ReadAloudButton> {
  bool _hasFailed = false;

  @override
  void didUpdateWidget(ReadAloudButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another sentence gets its own chance to play.
    if (oldWidget.audioPath != widget.audioPath) _hasFailed = false;
  }

  bool get _canPlay => widget.audioPath != null && !_hasFailed;

  Future<void> _play() async {
    final path = widget.audioPath;
    if (path == null) return;
    final isPlaying = await widget.audio.play(path);
    if (!isPlaying && mounted) setState(() => _hasFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final canPlay = _canPlay;
    return IconButton(
      tooltip: canPlay ? StoriesTexts.readAloud : StoriesTexts.noVoice,
      constraints: const BoxConstraints.tightFor(
        width: ReadAloudButton.size,
        height: ReadAloudButton.size,
      ),
      iconSize: ReadAloudButton._iconSize,
      color: widget.color,
      disabledColor: widget.color.withValues(alpha: 0.4),
      onPressed: canPlay ? _play : null,
      icon: Icon(canPlay ? Icons.volume_up_rounded : Icons.volume_off_rounded),
    );
  }
}
