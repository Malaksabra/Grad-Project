import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/stories/question_stories/models/question_story_models.dart';

// flutter test runs from the mobile folder, so this is the real shipped file.
const String _storiesFile = 'assets/data/question_stories.json';

QuestionStoryLibrary _loadLibrary() {
  final rawJson = File(_storiesFile).readAsStringSync();
  return QuestionStoryLibrary.fromJson(
    jsonDecode(rawJson) as Map<String, dynamic>,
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

    test('keeps the ready stories first, then the placeholders', () {
      final library = _loadLibrary();

      final readyFlags = library.stories.map((story) => story.isReady);
      expect(readyFlags, [true, true, false, false]);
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

    // Catches a mistyped path before the child sees a broken picture.
    test('points every picture to a file that exists', () {
      final library = _loadLibrary();

      for (final page in _allPages(library)) {
        final paths = [
          page.imagePath,
          for (final choice in page.choices) ?choice.imagePath,
        ];
        for (final path in paths) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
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
