import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/feedback/reaction_overlay.dart';
import '../../stories_colors.dart';
import '../../stories_texts.dart';
import '../../widgets/read_aloud_button.dart';
import '../../widgets/story_navigation_button.dart';
import '../../widgets/story_page_image.dart';
import '../../widgets/story_sentence_card.dart';
import '../logic/question_story_session.dart';
import '../logic/story_progress_tracker.dart';
import '../models/question_story_models.dart';
import '../question_stories_colors.dart';
import '../question_stories_texts.dart';
import '../widgets/question_story_top_bar.dart';
import '../widgets/story_choices.dart';
import 'my_story_screen.dart';

/// Shows a story picture by picture. Under each picture there is a question;
/// a correct answer makes the child "tell" that part of the story.
class QuestionStoryScreen extends StatefulWidget {
  const QuestionStoryScreen({
    super.key,
    required this.story,
    required this.myStoryTitle,
    this.startStep = 0,
    this.tracker,
    this.audio,
  });

  final QuestionStory story;

  /// Title of the final "my story" page.
  final String myStoryTitle;

  /// The page to start on, for a story left in the middle today.
  final int startStep;

  /// Saves the page reached and the answers. Leave empty to save on the
  /// phone. Tests pass a fake here.
  final StoryProgressTracker? tracker;

  /// Plays the recorded voices. Leave empty to use the phone's player.
  final AudioService? audio;

  @override
  State<QuestionStoryScreen> createState() => _QuestionStoryScreenState();
}

class _QuestionStoryScreenState extends State<QuestionStoryScreen> {
  static const double _screenPadding = 20;
  static const double _gap = 20;
  static const double _imageRadius = 24;
  // The pictures are made at this shape, so the whole picture is visible.
  static const double _imageAspectRatio = 1024 / 559;

  late final QuestionStorySession _session = QuestionStorySession(
    story: widget.story,
    startStep: widget.startStep,
  );
  late final StoryProgressTracker _tracker =
      widget.tracker ?? StoryProgressTracker();
  late final AudioService _audio = widget.audio ?? AssetAudioService();
  final ReactionFeedback _reaction = ReactionFeedback();

  @override
  void dispose() {
    _reaction.dispose();
    // No voice goes on after the story is closed (18.3).
    _audio.dispose();
    super.dispose();
  }

  void _choose(int choiceIndex) {
    final hadWrongAnswer = _session.hasWrongAnswer;
    final result = _session.choose(choiceIndex);
    setState(() {});
    // The same balloons and "try again" bubble as everywhere in the app.
    if (result == AnswerResult.correct) {
      _reaction.good();
    } else if (result == AnswerResult.wrong) {
      _reaction.tryAgain();
    }
    if (result == AnswerResult.correct) {
      _tracker.recordAnswer(
        widget.story.id,
        _session.stepIndex,
        isFirstTry: !hadWrongAnswer,
      );
    }
  }

  void _goToNext() {
    if (_session.isLastStep) {
      _openMyStory();
      return;
    }
    _audio.stop();
    _reaction.clear();
    setState(_session.next);
    _tracker.reachStep(widget.story.id, _session.stepIndex);
  }

  Future<void> _openMyStory() async {
    await StarsManager.instance.awardStarForUnit(
      type: StarUnitType.story,
      unitId: widget.story.id,
    );
    await _tracker.completeStory(widget.story.id);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MyStoryScreen(
          title: widget.myStoryTitle,
          lines: _session.told,
          onStartAgain: (context) => _startAgain(context, widget),
          audio: widget.audio,
        ),
      ),
    );
  }

  // Opens the same story again from its first page. It runs from the "my
  // story" page, after this page is gone, so it gets what it needs from
  // [screen] and not from this state.
  static void _startAgain(BuildContext context, QuestionStoryScreen screen) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuestionStoryScreen(
          story: screen.story,
          myStoryTitle: screen.myStoryTitle,
          tracker: screen.tracker,
          audio: screen.audio,
        ),
      ),
    );
  }

  Widget _readAloud(String? audioPath) => ReadAloudButton(
    audioPath: audioPath,
    audio: _audio,
    color: StoriesColors.text,
  );

  @override
  Widget build(BuildContext context) {
    final page = _session.currentPage;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(_screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuestionStoryTopBar(
                    pageCount: _session.stepCount,
                    currentIndex: _session.stepIndex,
                  ),
                  const SizedBox(height: _gap),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(_imageRadius),
                    child: AspectRatio(
                      aspectRatio: _imageAspectRatio,
                      child: StoryPageImage(
                        imagePath: page.imagePath,
                        fallbackColor: StoriesColors.background,
                      ),
                    ),
                  ),
                  const SizedBox(height: _gap),
                  StorySentenceCard(
                    text: page.question,
                    backgroundColor: StoriesColors.background,
                    edgeColor: StoriesColors.edge,
                    textColor: StoriesColors.text,
                    trailing: _readAloud(page.questionAudio),
                  ),
                  const SizedBox(height: _gap),
                  StoryChoices(session: _session, onChoose: _choose),
                  const SizedBox(height: _gap),
                  _buildFeedback(),
                  StoryNavigationButton(
                    label: _session.isLastStep
                        ? StoriesTexts.finish
                        : StoriesTexts.next,
                    backgroundColor: StoriesColors.background,
                    edgeColor: StoriesColors.edge,
                    textColor: StoriesColors.text,
                    onPressed: _session.isAnswered ? _goToNext : null,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(child: ReactionOverlay(feedback: _reaction)),
        ],
      ),
    );
  }

  /// After a correct answer: the sentence the child "told", or a short
  /// praise on practice questions. After a wrong answer: a gentle retry.
  Widget _buildFeedback() {
    if (_session.isAnswered) {
      final line = _session.currentLine;
      return Padding(
        padding: const EdgeInsets.only(bottom: _gap),
        child: StorySentenceCard(
          text: line ?? _praise(),
          backgroundColor: QuestionStoriesColors.correctBackground,
          edgeColor: QuestionStoriesColors.correctEdge,
          textColor: StoriesColors.text,
          trailing: line == null
              ? null
              : _readAloud(_session.currentPage.storyLineAudio),
        ),
      );
    }
    if (_session.hasWrongAnswer) {
      return Padding(
        padding: const EdgeInsets.only(bottom: _gap),
        child: Text(
          QuestionStoriesTexts.tryAgain,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: StoriesColors.text),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  String _praise() {
    const praises = QuestionStoriesTexts.praises;
    return praises[_session.stepIndex % praises.length];
  }
}
