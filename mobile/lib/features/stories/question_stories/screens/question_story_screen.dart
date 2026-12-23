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
import '../../widgets/story_subtitle.dart';
import '../logic/question_story_session.dart';
import '../logic/story_progress_tracker.dart';
import '../models/question_story_models.dart';
import '../widgets/question_story_top_bar.dart';
import '../widgets/story_choices.dart';
import 'story_done_screen.dart';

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
  static const double _frameWidth = 3;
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

  // Goes up whenever a new voice starts, so a voice that ends late does not
  // start the next one after the child moved on.
  int _voiceTurn = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakQuestion();
    });
  }

  @override
  void dispose() {
    _voiceTurn++;
    _reaction.dispose();
    // No voice goes on after the story is closed (18.3).
    _audio.dispose();
    super.dispose();
  }

  void _choose(int choiceIndex) {
    final hadWrongAnswer = _session.hasWrongAnswer;
    final page = _session.currentPage;
    final result = _session.choose(choiceIndex);
    if (result == AnswerResult.ignored) return;
    setState(() {});
    // The choice says its name, and a correct answer then tells its part of
    // the story (SD8).
    _speakAnswer(
      page.choices[choiceIndex].labelAudio,
      result == AnswerResult.correct ? page.storyLineAudio : null,
    );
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
      _finishStory();
      return;
    }
    _reaction.clear();
    setState(_session.next);
    _tracker.reachStep(widget.story.id, _session.stepIndex);
    _speakQuestion();
  }

  /// Reads the question of the page aloud as soon as it shows (SD8, 14.1).
  /// The read-aloud button next to it says it again.
  void _speakQuestion() {
    _voiceTurn++;
    final voice = _session.currentPage.questionAudio;
    if (voice == null) {
      _audio.stop();
    } else {
      _audio.play(voice);
    }
  }

  Future<void> _speakAnswer(String? choiceVoice, String? lineVoice) async {
    final turn = ++_voiceTurn;
    if (choiceVoice != null) {
      await _audio.playToEnd(choiceVoice);
      if (!mounted || turn != _voiceTurn) return;
    }
    if (lineVoice != null) {
      _audio.play(lineVoice);
    } else if (choiceVoice == null) {
      // Nothing to say: the question stops, as the child has answered.
      _audio.stop();
    }
  }

  Future<void> _finishStory() async {
    await StarsManager.instance.awardStarForUnit(
      type: StarUnitType.story,
      unitId: widget.story.id,
    );
    await _tracker.completeStory(widget.story.id);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => StoryDoneScreen(
          myStoryTitle: widget.myStoryTitle,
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
                  // A thin frame holds the picture and, after a correct
                  // answer, its subtitle together as one story picture.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_imageRadius),
                      border: Border.all(
                        color: StoriesColors.edge,
                        width: _frameWidth,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(_frameWidth),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          _imageRadius - _frameWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AspectRatio(
                              aspectRatio: _imageAspectRatio,
                              child: StoryPageImage(
                                imagePath: page.imagePath,
                                fallbackColor: StoriesColors.background,
                              ),
                            ),
                            // After a correct answer the story goes on: the
                            // told sentence shows under the picture like a
                            // subtitle, as the "my story" book shows it.
                            if (_session.isAnswered &&
                                _session.currentLine != null)
                              StorySubtitle(
                                text: _session.currentLine!,
                                trailing: ReadAloudButton(
                                  audioPath: page.storyLineAudio,
                                  audio: _audio,
                                  color: StorySubtitle.textColor,
                                ),
                              ),
                          ],
                        ),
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
                  StoryNavigationButton(
                    label: _session.isLastStep
                        ? StoriesTexts.finish
                        : StoriesTexts.next,
                    backgroundColor: StoriesColors.main,
                    edgeColor: StoriesColors.mainEdge,
                    textColor: StoriesColors.onMain,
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
}
