import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

import '../communication_colors.dart';
import '../communication_texts.dart';
import '../services/mama_call.dart';
import '../services/speech_service.dart';
import '../widgets/action_buttons.dart';
import '../widgets/breathing_friend.dart';
import '../widgets/hold_to_close_button.dart';

/// Calls mama until she comes, while the child breathes with a friend
/// (requirements 6.2 and 6.3). Only a long press closes it.
class PainCallScreen extends StatefulWidget {
  const PainCallScreen({
    super.key,
    required this.emoji,
    required this.sentence,
    required this.speechService,
  });

  final String emoji;

  // What hurts and how much, so mama can also read it when she comes.
  final String sentence;
  final SpeechService speechService;

  @override
  State<PainCallScreen> createState() => _PainCallScreenState();
}

class _PainCallScreenState extends State<PainCallScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 20;
  static const double _emojiSize = 48;

  late final MamaCall _call = MamaCall(
    speechService: widget.speechService,
    message: CommunicationTexts.callMama(widget.sentence),
  );

  @override
  void initState() {
    super.initState();
    _call.start();
  }

  @override
  void dispose() {
    _call.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      // The phone's back button must not close it either.
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(CommunicationTexts.mamaIsComing),
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.background,
          foregroundColor: CommunicationColors.text,
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(_screenPadding),
                    child: Column(
                      children: [
                        Text(
                          widget.emoji,
                          style: const TextStyle(fontSize: _emojiSize),
                        ),
                        Text(
                          widget.sentence,
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge?.copyWith(
                            color: CommunicationColors.text,
                          ),
                        ),
                        const SizedBox(height: _gap),
                        const BreathingFriend(),
                        const SizedBox(height: _gap),
                        SoundButton(
                          onPressed: () =>
                              _call.sayInstead(CommunicationTexts.calmGuidance),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(_screenPadding),
                child: HoldToCloseButton(
                  onClosed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
