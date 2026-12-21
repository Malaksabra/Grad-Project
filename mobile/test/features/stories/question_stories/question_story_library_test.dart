import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/child/child_gender.dart';
import 'package:grad_project/features/stories/question_stories/models/question_story_models.dart';

// flutter test runs from the mobile folder, so this is the real shipped file.
const String _storiesFile = 'assets/data/question_stories.json';

QuestionStoryLibrary _loadLibrary({ChildGender gender = ChildGender.boy}) {
  final rawJson = File(_storiesFile).readAsStringSync();
  return QuestionStoryLibrary.fromJson(
    jsonDecode(rawJson) as Map<String, dynamic>,
    gender: gender,
  );
}

Iterable<QuestionPage> _allPages(QuestionStoryLibrary library) sync* {
  for (final story in library.stories) {
    yield* story.pages;
    yield* story.practicePages;
  }
}

void main() {
  group('stories.json', () {
    test('has two ready stories and two placeholders', () {
      final library = _loadLibrary();

      expect(library.stories.where((story) => story.isReady), hasLength(2));
      expect(library.stories.where((story) => !story.isReady), hasLength(2));
    });

    test('lists the cards in order: two coming soon, then the ready ones', () {
      final library = _loadLibrary();

      expect(library.stories.map((story) => story.id), [
        'play_with_friend',
        'creative_turns',
        'sharing',
        'feelings',
      ]);
    });

    test('gives every story a title and a card picture that exists', () {
      final library = _loadLibrary();

      for (final story in library.stories) {
        expect(story.title, isNotEmpty);
        expect(story.title, isNot('PLACEHOLDER'));
        expect(File(story.cardImage!).existsSync(), isTrue, reason: story.id);
      }
    });

    // Requirement 14.4: exactly three options for every question.
    test('gives every question exactly three options', () {
      final library = _loadLibrary();

      for (final page in _allPages(library)) {
        expect(page.choices, hasLength(3), reason: page.question);
      }
    });

    test('has no pages in a placeholder', () {
      final library = _loadLibrary();

      for (final story in library.stories.where((story) => !story.isReady)) {
        expect(story.pages, isEmpty);
      }
    });

    test('gives every question at least one correct answer', () {
      final library = _loadLibrary();

      for (final page in _allPages(library)) {
        expect(
          page.choices.where((choice) => choice.isCorrect),
          isNotEmpty,
          reason: page.question,
        );
        expect(page.choices.length, greaterThanOrEqualTo(2));
      }
    });

    test('gives every story page a sentence for the child to tell', () {
      final library = _loadLibrary();

      for (final story in library.stories) {
        for (final page in story.pages) {
          expect(page.storyLine, isNotNull, reason: page.question);
        }
      }
    });

    test('a girl tells the story about herself as a girl (3.2)', () {
      String? lastLine(ChildGender gender) => _loadLibrary(gender: gender)
          .stories
          .firstWhere((story) => story.id == 'feelings')
          .pages
          .last
          .storyLine;

      expect(lastLine(ChildGender.boy), endsWith('وأنا كمان فرحان.'));
      expect(lastLine(ChildGender.girl), endsWith('وأنا كمان فرحانة.'));
    });

    // Requirement 12.5: characters are called by their role, never by a
    // name, so no text may wait for a name to be filled in.
    test('has no name markers to fill in', () {
      final library = _loadLibrary();
      final texts = [
        library.myStoryTitle,
        for (final page in _allPages(library)) ...[
          page.question,
          ?page.storyLine,
        ],
      ];

      for (final text in texts) {
        expect(text, isNot(contains('{')), reason: text);
      }
    });

    // Catches a mistyped path before the child sees a broken picture, and a
    // folder that pubspec.yaml does not ship with the app.
    for (final gender in ChildGender.values) {
      test('points every ${gender.name} picture to a shipped file', () {
        final pubspec = File('pubspec.yaml').readAsStringSync();

        for (final page in _allPages(_loadLibrary(gender: gender))) {
          final paths = [
            page.imagePath,
            for (final choice in page.choices) choice.imagePath!,
          ];
          for (final path in paths) {
            final folder = path.substring(0, path.lastIndexOf('/') + 1);
            expect(File(path).existsSync(), isTrue, reason: path);
            expect(pubspec, contains('- $folder'), reason: path);
          }
        }
      });
    }

    test('shows a boy in the boy story and a girl in the girl story', () {
      for (final gender in ChildGender.values) {
        for (final page in _allPages(_loadLibrary(gender: gender))) {
          expect(page.imagePath, contains('/${gender.name}/'));
        }
      }
    });

    // The friend in the girl's pictures is a girl.
    test('a girl talks about her friend as a girl (3.2)', () {
      for (final page in _allPages(_loadLibrary(gender: ChildGender.girl))) {
        expect(page.question, isNot(contains('صاحبي')));
        expect(page.storyLine, isNot(contains('صاحبي')));
      }
    });

    // The friend's toy is torn, as in its picture, for a boy and a girl.
    for (final gender in ChildGender.values) {
      test('the ${gender.name} story says the toy is torn, not broken', () {
        final library = _loadLibrary(gender: gender);
        final page = library.storyById('feelings')!.pages.first;

        expect(page.choices.firstWhere((c) => c.isCorrect).label, 'اتقطعت');
        expect(page.storyLine, contains('اتقطعت'));
        for (final anyPage in _allPages(library)) {
          for (final choice in anyPage.choices) {
            expect(choice.label, isNot(contains('اتكسر')));
          }
          expect(anyPage.storyLine ?? '', isNot(contains('اتكسر')));
        }
      });
    }
  });

  group('boy and girl wording (3.2)', () {
    const json = {
      'myStory': {'title': 'My story', 'button': 'my story'},
      'stories': [
        {
          'id': 'one',
          'title': 'one',
          'status': 'ready',
          'pages': [
            {
              'image': 'a.png',
              'question': {
                'boy': 'Are you happy (boy)?',
                'girl': 'Are you happy (girl)?',
                'audioBoy': 'assets/audio/boy.mp3',
                'audioGirl': 'assets/audio/girl.mp3',
              },
              'choices': [
                {'label': 'yes', 'correct': true},
                {
                  'label': {'text': 'no', 'audio': 'assets/audio/no.mp3'},
                  'correct': false,
                },
              ],
              'storyLine': {'text': 'I know.', 'girl': 'I know (girl).'},
            },
          ],
        },
      ],
    };

    QuestionPage pageFor(ChildGender gender) => QuestionStoryLibrary.fromJson(
      json,
      gender: gender,
    ).stories.single.pages.single;

    test('a boy gets the boy wording and voice', () {
      final page = pageFor(ChildGender.boy);

      expect(page.question, 'Are you happy (boy)?');
      expect(page.questionAudio, 'assets/audio/boy.mp3');
      expect(page.storyLine, 'I know.');
    });

    test('a girl gets the girl wording and voice', () {
      final page = pageFor(ChildGender.girl);

      expect(page.question, 'Are you happy (girl)?');
      expect(page.questionAudio, 'assets/audio/girl.mp3');
      expect(page.storyLine, 'I know (girl).');
    });

    test('a plain text is the same for both, with no voice yet', () {
      final page = pageFor(ChildGender.girl);

      expect(page.choices.first.label, 'yes');
      expect(page.choices.first.labelAudio, isNull);
      expect(page.choices.last.labelAudio, 'assets/audio/no.mp3');
    });
  });

  group('QuestionStoryLibrary', () {
    test('finds a story by its id', () {
      final library = _loadLibrary();

      expect(library.storyById('sharing')?.isReady, isTrue);
    });

    test('returns null for an unknown id', () {
      final library = _loadLibrary();

      expect(library.storyById('nothing'), isNull);
    });
  });
}
