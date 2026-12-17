import 'package:grad_project/core/audio/audio_service.dart';
import 'package:grad_project/core/child/child_gender.dart';
import 'package:grad_project/features/stories/question_stories/data/question_story_repository.dart';
import 'package:grad_project/features/stories/question_stories/data/story_progress_storage.dart';
import 'package:grad_project/features/stories/question_stories/models/question_story_models.dart';
import 'package:grad_project/features/stories/question_stories/models/story_progress.dart';

/// A tiny story for the tests: two story pages and one practice question.
/// The English texts keep the tests easy to read.
const String sampleMyStoryTitle = 'My story';

const QuestionStory sampleStory = QuestionStory(
  id: 'sample',
  title: 'sample',
  status: QuestionStoryStatus.ready,
  pages: [
    QuestionPage(
      imagePath: 'a.png',
      question: 'Where is my friend?',
      questionAudio: 'assets/audio/where.mp3',
      choices: [
        QuestionChoice(
          label: 'wrong one',
          isCorrect: false,
          labelAudio: 'assets/audio/wrong.mp3',
        ),
        QuestionChoice(
          label: 'right one',
          isCorrect: true,
          labelAudio: 'assets/audio/right.mp3',
        ),
      ],
      storyLine: 'I saw my friend.',
      storyLineAudio: 'assets/audio/line.mp3',
    ),
    QuestionPage(
      imagePath: 'b.png',
      question: 'Second?',
      choices: [
        QuestionChoice(label: 'second right', isCorrect: true),
        QuestionChoice(label: 'second wrong', isCorrect: false),
      ],
      storyLine: 'Second line.',
    ),
  ],
  practicePages: [
    QuestionPage(
      imagePath: 'c.png',
      question: 'Practice?',
      choices: [
        QuestionChoice(label: 'practice right', isCorrect: true),
        QuestionChoice(label: 'practice wrong', isCorrect: false),
      ],
    ),
  ],
);

/// Keeps the stories progress in memory instead of on the phone.
class InMemoryStoryProgressStorage implements StoryProgressStorage {
  final Map<String, StoryProgress> progress = {};
  final Set<String> completed = {};
  final List<StoryAnswerRecord> answers = [];

  @override
  Future<StoryProgress?> readProgress(String storyId) async =>
      progress[storyId];

  @override
  Future<void> writeProgress(String storyId, StoryProgress value) async =>
      progress[storyId] = value;

  @override
  Future<Set<String>> readCompletedStories() async => {...completed};

  @override
  Future<void> writeCompletedStories(Set<String> storyIds) async => completed
    ..clear()
    ..addAll(storyIds);

  @override
  Future<List<StoryAnswerRecord>> readAnswers() async => [...answers];

  @override
  Future<void> addAnswer(StoryAnswerRecord record) async => answers.add(record);
}

/// A clock the tests can move forward.
class FakeStoryClock {
  DateTime time = DateTime(2026, 12, 17, 10);

  DateTime now() => time;
}

/// Plays nothing, and remembers what it was asked to play.
class FakeAudioService implements AudioService {
  FakeAudioService({this.canPlay = true});

  bool canPlay;
  final List<String> played = [];
  int stops = 0;
  int disposes = 0;

  @override
  Future<bool> play(String assetPath) async {
    played.add(assetPath);
    return canPlay;
  }

  /// The voice "ends" as soon as it starts.
  @override
  Future<bool> playToEnd(String assetPath) => play(assetPath);

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> dispose() async => disposes++;
}

/// Serves a fixed library, or fails when [library] is null.
class FakeStoryRepository implements QuestionStoryRepository {
  FakeStoryRepository(this.library);

  QuestionStoryLibrary? library;
  ChildGender? requestedGender;

  @override
  Future<QuestionStoryLibrary> load({
    ChildGender gender = ChildGender.boy,
  }) async {
    requestedGender = gender;
    final value = library;
    if (value == null) throw Exception('no stories');
    return value;
  }
}

/// [sampleStory] and one story that is coming soon.
const QuestionStoryLibrary sampleLibrary = QuestionStoryLibrary(
  myStoryTitle: sampleMyStoryTitle,
  myStoryButton: sampleMyStoryTitle,
  stories: [
    QuestionStory(
      id: 'soon',
      title: 'Coming story',
      status: QuestionStoryStatus.placeholder,
      pages: [],
    ),
    sampleStory,
  ],
);
