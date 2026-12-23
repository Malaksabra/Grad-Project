import 'package:flutter/material.dart';

import '../../child_profile/character/child_friend.dart';
import '../communication_colors.dart';
import '../communication_texts.dart';

/// The child's friend at the top of a page: it talks to the child in a speech bubble,
/// and the speaker button reads the message out loud.
class FriendGuide extends StatelessWidget {
  const FriendGuide({
    super.key,
    required this.message,
    required this.onListen,
    this.hue = CommunicationHue.blue,
  });

  final String message;
  final VoidCallback onListen;
  final CommunicationHue hue;

  static const double _faceSize = 84;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const ChildFriendFace(size: _faceSize),
        const SizedBox(width: _gap),
        Expanded(
          child: _SpeechBubble(message: message, onListen: onListen, hue: hue),
        ),
      ],
    );
  }
}

/// The bubble with the friend's words and the speaker button.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({
    required this.message,
    required this.onListen,
    required this.hue,
  });

  final String message;
  final VoidCallback onListen;
  final CommunicationHue hue;

  static const double _radius = 24;
  static const double _borderWidth = 2;
  static const double _padding = 12;
  static const Duration _fadeDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: hue.edge, width: _borderWidth),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            Expanded(
              // The text fades when the friend has something new to say.
              child: AnimatedSwitcher(
                duration: _fadeDuration,
                child: Text(
                  message,
                  key: ValueKey(message),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: hue.text),
                ),
              ),
            ),
            IconButton(
              onPressed: onListen,
              tooltip: CommunicationTexts.listen.current,
              color: hue.text,
              icon: const Icon(Icons.volume_up_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
