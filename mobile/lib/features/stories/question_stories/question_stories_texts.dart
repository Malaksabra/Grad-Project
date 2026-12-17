// Arabic texts of the question stories, kept in one place.
class QuestionStoriesTexts {
  const QuestionStoriesTexts._();

  static const String tryAgain =
      '\u0646\u062C\u0631\u0651\u0628 \u062A\u0627\u0646\u064A';
  static const String loadError =
      '\u062D\u0635\u0644\u062A \u0645\u0634\u0643\u0644\u0629\u060C \u062C\u0631\u0651\u0628 \u062A\u0627\u0646\u064A.';

  /// Short praise for practice questions. They take turns, so the child
  /// does not hear the same word every time.
  static const List<String> praises = [
    '\u0628\u0631\u0627\u0641\u0648 \u0639\u0644\u064A\u0643!',
    '\u0634\u0627\u0637\u0631!',
    '\u0623\u062D\u0633\u0646\u062A!',
  ];
}
