import '../models/question_story_models.dart';

/// What happened when the child tapped an answer.
enum AnswerResult { correct, wrong, ignored }

/// One sentence the child "told", with its recorded voice when there is one
/// and the picture of its page.
typedef ToldLine = ({String text, String? audio, String image});

/// Follows one child through one story: the current page, the answers
/// tried, and the sentences the child has "told" so far.
///
/// It holds no widgets, so the rules of the story can be tested alone.
/// Practice questions come after the story pages and tell no sentence.
class QuestionStorySession {
  /// Starts on [startStep], for a story left in the middle. The pages before
  /// it were all answered correctly, so their sentences are told already.
  QuestionStorySession({required QuestionStory story, int startStep = 0})
    : _steps = [...story.pages, ...story.practicePages] {
    _stepIndex = startStep.clamp(0, _steps.length - 1);
    for (final page in _steps.take(_stepIndex)) {
      _tell(page);
    }
  }

  final List<QuestionPage> _steps;
  final List<ToldLine> _told = [];
  final Set<int> _wrongChoices = {};

  int _stepIndex = 0;
  int? _correctIndex;

  int get stepCount => _steps.length;
  int get stepIndex => _stepIndex;
  QuestionPage get currentPage => _steps[_stepIndex];

  bool get isLastStep => _stepIndex == _steps.length - 1;
  bool get isAnswered => _correctIndex != null;
  bool get hasWrongAnswer => _wrongChoices.isNotEmpty;

  /// The choice the child answered correctly, or null before that.
  int? get correctIndex => _correctIndex;

  /// The sentences told so far, in order.
  List<String> get toldLines => [for (final line in _told) line.text];

  /// The sentences told so far, with their voices.
  List<ToldLine> get told => List.unmodifiable(_told);

  /// The sentence of the current page, or null on a practice question.
  String? get currentLine => currentPage.storyLine;

  bool isWrong(int choiceIndex) => _wrongChoices.contains(choiceIndex);

  AnswerResult choose(int choiceIndex) {
    if (isAnswered || isWrong(choiceIndex)) return AnswerResult.ignored;

    if (currentPage.choices[choiceIndex].isCorrect) {
      _correctIndex = choiceIndex;
      _tell(currentPage);
      return AnswerResult.correct;
    }

    _wrongChoices.add(choiceIndex);
    return AnswerResult.wrong;
  }

  /// Moves to the next page. Does nothing until the question is answered,
  /// and on the last page.
  void next() {
    if (!isAnswered || isLastStep) return;

    _stepIndex++;
    _correctIndex = null;
    _wrongChoices.clear();
  }

  void _tell(QuestionPage page) {
    final line = page.storyLine;
    if (line == null) return;
    _told.add((text: line, audio: page.storyLineAudio, image: page.imagePath));
  }
}
