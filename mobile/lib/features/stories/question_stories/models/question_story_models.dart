import '../../../../core/child/child_gender.dart';

/// One answer the child can pick under a story picture.
class QuestionChoice {
  const QuestionChoice({
    required this.label,
    required this.isCorrect,
    this.imagePath,
    this.labelAudio,
  });

  factory QuestionChoice.fromJson(
    Map<String, dynamic> json, {
    ChildGender gender = ChildGender.boy,
  }) {
    final label = StoryText.fromJson(json['label'], gender);
    return QuestionChoice(
      label: label.text,
      labelAudio: label.audio,
      imagePath: _imageFrom(json['image'], gender),
      isCorrect: json['correct'] as bool,
    );
  }

  final String label;

  /// The recorded voice of [label], or null until it is recorded.
  final String? labelAudio;

  /// Null when the choice is shown as text only.
  final String? imagePath;

  final bool isCorrect;
}

/// One picture of a story, with the question shown under it.
class QuestionPage {
  const QuestionPage({
    required this.imagePath,
    required this.question,
    required this.choices,
    this.questionAudio,
    this.storyLine,
    this.storyLineAudio,
  });

  factory QuestionPage.fromJson(
    Map<String, dynamic> json, {
    ChildGender gender = ChildGender.boy,
  }) {
    final question = StoryText.fromJson(json['question'], gender);
    final storyLine = json['storyLine'] == null
        ? null
        : StoryText.fromJson(json['storyLine'], gender);
    return QuestionPage(
      imagePath: _imageFrom(json['image'], gender)!,
      question: question.text,
      questionAudio: question.audio,
      choices: [
        for (final choice in json['choices'] as List<dynamic>)
          QuestionChoice.fromJson(
            choice as Map<String, dynamic>,
            gender: gender,
          ),
      ],
      storyLine: storyLine?.text,
      storyLineAudio: storyLine?.audio,
    );
  }

  final String imagePath;

  final String question;

  /// The recorded voice of [question], or null until it is recorded.
  final String? questionAudio;

  final List<QuestionChoice> choices;

  /// The sentence the child "tells" after a correct answer. Practice
  /// questions have none, because they are not part of the story.
  final String? storyLine;

  /// The recorded voice of [storyLine], or null until it is recorded.
  final String? storyLineAudio;
}

/// Whether a story is finished, or only holds a place for a later one.
enum QuestionStoryStatus {
  ready,
  placeholder;

  static QuestionStoryStatus fromJson(String value) {
    return value == 'ready'
        ? QuestionStoryStatus.ready
        : QuestionStoryStatus.placeholder;
  }
}

/// A social story: its pictures in order, and optional practice questions.
class QuestionStory {
  const QuestionStory({
    required this.id,
    required this.title,
    required this.status,
    required this.pages,
    this.cardImage,
    this.practicePages = const [],
  });

  factory QuestionStory.fromJson(
    Map<String, dynamic> json, {
    ChildGender gender = ChildGender.boy,
  }) {
    final status = QuestionStoryStatus.fromJson(json['status'] as String);
    final pages = _pagesFrom(json['pages'], gender);
    return QuestionStory(
      id: json['id'] as String,
      title: json['title'] as String,
      cardImage: json['cardImage'] as String?,
      // A story with no pages cannot be played, so it is "coming soon".
      status: pages.isEmpty ? QuestionStoryStatus.placeholder : status,
      pages: pages,
      practicePages: _pagesFrom(json['practice'], gender),
    );
  }

  final String id;
  final String title;

  /// The picture on the story's card in the list.
  final String? cardImage;

  final QuestionStoryStatus status;
  final List<QuestionPage> pages;
  final List<QuestionPage> practicePages;

  bool get isReady => status == QuestionStoryStatus.ready;

  static List<QuestionPage> _pagesFrom(Object? json, ChildGender gender) {
    if (json == null) return const [];
    return [
      for (final page in json as List<dynamic>)
        QuestionPage.fromJson(page as Map<String, dynamic>, gender: gender),
    ];
  }
}

/// Everything in `question_stories.json`.
class QuestionStoryLibrary {
  const QuestionStoryLibrary({
    required this.myStoryTitle,
    required this.myStoryButton,
    required this.stories,
  });

  /// Reads the stories with the wording for [gender].
  factory QuestionStoryLibrary.fromJson(
    Map<String, dynamic> json, {
    ChildGender gender = ChildGender.boy,
  }) {
    final myStory = json['myStory'] as Map<String, dynamic>;
    return QuestionStoryLibrary(
      myStoryTitle: StoryText.fromJson(myStory['title'], gender).text,
      myStoryButton: StoryText.fromJson(myStory['button'], gender).text,
      stories: [
        for (final story in json['stories'] as List<dynamic>)
          QuestionStory.fromJson(story as Map<String, dynamic>, gender: gender),
      ],
    );
  }

  final String myStoryTitle;

  final String myStoryButton;

  /// Every story, in the order of the cards: the ready ones and the ones
  /// that are coming soon.
  final List<QuestionStory> stories;

  /// The stories the child can play.
  Iterable<QuestionStory> get readyStories =>
      stories.where((story) => story.isReady);

  /// Looks a story up by its id, or returns null if there is none.
  QuestionStory? storyById(String id) {
    for (final story in stories) {
      if (story.id == id) return story;
    }
    return null;
  }
}

/// A text of the stories file, with its recorded voice, for one gender.
///
/// In the file a text is one of:
/// - a plain string, the same for a boy and a girl, with no voice yet;
/// - `{"text": "...", "audio": "..."}`, the same for both, with a voice;
/// - `{"boy": "...", "girl": "...", "audioBoy": "...", "audioGirl": "..."}`
///   when the wording or the voice differs. Any missing part falls back to
///   `text` and `audio`.
///
/// Audio paths start with `assets/`, like the pictures. Their folder must be
/// listed under `assets:` in pubspec.yaml.
class StoryText {
  const StoryText(this.text, [this.audio]);

  factory StoryText.fromJson(Object? json, ChildGender gender) {
    if (json is String) return StoryText(json);
    final map = json as Map<String, dynamic>;
    final isBoy = gender == ChildGender.boy;
    final text = (isBoy ? map['boy'] : map['girl']) ?? map['text'];
    final audio = (isBoy ? map['audioBoy'] : map['audioGirl']) ?? map['audio'];
    return StoryText(text as String, audio as String?);
  }

  final String text;

  /// The recorded voice, or null until it is recorded.
  final String? audio;
}

/// A picture of the stories file for one gender: a plain path, the same for
/// a boy and a girl, or `{"boy": "...", "girl": "..."}`.
String? _imageFrom(Object? json, ChildGender gender) {
  if (json is! Map<String, dynamic>) return json as String?;
  return json[gender.name] as String?;
}
