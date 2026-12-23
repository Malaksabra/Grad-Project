import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../communication_colors.dart';
import '../communication_models.dart';
import '../communication_texts.dart';
import '../services/speech_service.dart';
import '../widgets/action_buttons.dart';

/// Shown after the "say it" button: the card, the sentence read aloud, and
/// praise (requirement 5.3). It is for learning only, so nothing is sent to
/// the parent and nothing is recorded.
class NeedResultScreen extends StatefulWidget {
  const NeedResultScreen({
    super.key,
    required this.item,
    required this.sentence,
    required this.speechService,
  });

  final NeedItem item;
  final String sentence;

  final SpeechService speechService;

  @override
  State<NeedResultScreen> createState() => _NeedResultScreenState();
}

class _NeedResultScreenState extends State<NeedResultScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 24;
  static const double _buttonGap = 8;
  static const double _emojiSize = 96;
  static const double _bubbleRadius = 24;
  static const double _bubbleBorderWidth = 2;
  static const double _bubblePadding = 16;

  final ReactionFeedback _feedback = ReactionFeedback();

  @override
  void initState() {
    super.initState();
    widget.speechService.speak(
      CommunicationTexts.sentenceThenPraise(widget.sentence),
    );
    // The overlay listens only once it is on the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _feedback.good();
    });
  }

  @override
  void dispose() {
    widget.speechService.stop();
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(CommunicationTexts.whatIWant),
        backgroundColor: AppColors.background,
        foregroundColor: CommunicationColors.text,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(_screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.item.emoji,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: _emojiSize),
                    ),
                    const SizedBox(height: _gap),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(_bubbleRadius),
                        border: Border.all(
                          color: CommunicationColors.edge,
                          width: _bubbleBorderWidth,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(_bubblePadding),
                        child: Text(
                          widget.sentence,
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge?.copyWith(
                            color: CommunicationColors.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: _gap),
                    Text(
                      CommunicationTexts.sentencePraise,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        color: CommunicationColors.text,
                      ),
                    ),
                    const SizedBox(height: _gap),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: PrimaryActionButton(
                            label: CommunicationTexts.anotherThing,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: _buttonGap),
                        Expanded(
                          child: SoundButton(
                            onPressed: () =>
                                widget.speechService.speak(widget.sentence),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: ReactionOverlay(feedback: _feedback)),
        ],
      ),
    );
  }
}
