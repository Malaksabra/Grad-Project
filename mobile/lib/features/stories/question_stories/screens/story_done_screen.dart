import 'package:flutter/material.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/feedback/reaction_overlay.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/story_navigation_button.dart';
import '../logic/question_story_session.dart';
import 'my_story_screen.dart';

/// Shown, upright like the rest of the app, when the child has answered
/// every question. It praises the child (4.4) and lets the child choose
/// what comes next: watch "my story", start the story again, or finish.
///
/// "My story" turns the phone sideways, and comes back here when it ends,
/// so nothing changes on the screen without the child choosing it.
class StoryDoneScreen extends StatefulWidget {
  const StoryDoneScreen({
    super.key,
    required this.myStoryTitle,
    required this.lines,
    required this.onStartAgain,
    this.audio,
    this.pageTime = MyStoryScreen.defaultPageTime,
  });

  /// Title of the "my story" book.
  final String myStoryTitle;

  /// The sentences the child told, for the "my story" book.
  final List<ToldLine> lines;

  /// Opens the story again from its first question, in place of this page.
  final void Function(BuildContext context) onStartAgain;

  /// Plays the recorded voices of the book. Leave empty to use the phone's
  /// player.
  final AudioService? audio;

  /// How long a book page stays while it has no recorded voice.
  final Duration pageTime;

  @override
  State<StoryDoneScreen> createState() => _StoryDoneScreenState();
}

class _StoryDoneScreenState extends State<StoryDoneScreen> {
  static const double _screenPadding = 24;
  static const double _gap = 16;
  static const double _starSize = 120;

  final ReactionFeedback _reaction = ReactionFeedback();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reaction.good();
    });
  }

  @override
  void dispose() {
    _reaction.dispose();
    super.dispose();
  }

  Future<void> _watchMyStory() {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyStoryScreen(
          title: widget.myStoryTitle,
          lines: widget.lines,
          audio: widget.audio,
          pageTime: widget.pageTime,
        ),
      ),
    );
  }

  Widget _button(
    String label,
    VoidCallback onPressed, {
    IconData? icon,
    bool isMain = false,
  }) {
    return StoryNavigationButton(
      label: label,
      icon: icon,
      backgroundColor: isMain ? StoriesColors.main : StoriesColors.background,
      edgeColor: isMain ? StoriesColors.mainEdge : StoriesColors.edge,
      textColor: isMain ? StoriesColors.onMain : StoriesColors.text,
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.all(_screenPadding),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - _screenPadding * 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: _starSize,
                        color: ReactionOverlay.starColor,
                      ),
                      const SizedBox(height: _gap),
                      Text(
                        StoriesTexts.theEnd,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: StoriesColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: _gap * 2),
                      if (widget.lines.isNotEmpty) ...[
                        // The icon tells the child the phone will turn.
                        _button(
                          StoriesTexts.watchMyStory,
                          _watchMyStory,
                          icon: Icons.screen_rotation_rounded,
                          isMain: true,
                        ),
                        const SizedBox(height: _gap),
                      ],
                      _button(
                        StoriesTexts.startAgain,
                        () => widget.onStartAgain(context),
                      ),
                      const SizedBox(height: _gap),
                      _button(
                        StoriesTexts.finish,
                        () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: ReactionOverlay(feedback: _reaction)),
        ],
      ),
    );
  }
}
