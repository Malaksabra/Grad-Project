import 'package:flutter/material.dart';

import '../../../../core/audio/audio_service.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/read_aloud_button.dart';
import '../../widgets/story_navigation_button.dart';
import '../../widgets/story_sentence_card.dart';
import '../logic/question_story_session.dart';

/// The whole story, told by the child with the sentences collected from the
/// correct answers. The child can finish, or start the story again (4.4).
class MyStoryScreen extends StatefulWidget {
  const MyStoryScreen({
    super.key,
    required this.title,
    required this.lines,
    required this.onStartAgain,
    this.audio,
  });

  final String title;
  final List<ToldLine> lines;

  /// Opens the story again from the beginning, in place of this page.
  final void Function(BuildContext context) onStartAgain;

  /// Plays the recorded voices. Leave empty to use the phone's player.
  final AudioService? audio;

  @override
  State<MyStoryScreen> createState() => _MyStoryScreenState();
}

class _MyStoryScreenState extends State<MyStoryScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 16;

  late final AudioService _audio = widget.audio ?? AssetAudioService();

  @override
  void dispose() {
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StorySentenceCard(
                text: widget.title,
                backgroundColor: StoriesColors.edge,
                edgeColor: StoriesColors.text,
                textColor: Colors.white,
              ),
              const SizedBox(height: _gap),
              Expanded(
                child: ListView.separated(
                  itemCount: widget.lines.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: _gap),
                  itemBuilder: (context, index) {
                    final line = widget.lines[index];
                    return StorySentenceCard(
                      text: line.text,
                      backgroundColor: StoriesColors.background,
                      edgeColor: StoriesColors.edge,
                      textColor: StoriesColors.text,
                      trailing: ReadAloudButton(
                        audioPath: line.audio,
                        audio: _audio,
                        color: StoriesColors.text,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: _gap),
              StoryNavigationButton(
                label: StoriesTexts.startAgain,
                backgroundColor: StoriesColors.background,
                edgeColor: StoriesColors.edge,
                textColor: StoriesColors.text,
                onPressed: () => widget.onStartAgain(context),
              ),
              const SizedBox(height: _gap),
              StoryNavigationButton(
                label: StoriesTexts.finish,
                backgroundColor: StoriesColors.background,
                edgeColor: StoriesColors.edge,
                textColor: StoriesColors.text,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
