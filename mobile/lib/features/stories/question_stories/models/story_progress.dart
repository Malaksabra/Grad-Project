/// Where the child stopped in one story, so it can go on from the same page
/// on the same day (requirement 4.2).
class StoryProgress {
  const StoryProgress({
    required this.day,
    required this.step,
    required this.isCompleted,
  });

  factory StoryProgress.fromJson(Map<String, dynamic> json) {
    return StoryProgress(
      day: json['day'] as String,
      step: json['step'] as int,
      isCompleted: json['completed'] as bool,
    );
  }

  /// The day as text, like "2026-12-17".
  final String day;

  /// The page the child reached, counted from 0. Practice questions come
  /// after the story pages.
  final int step;

  /// True when the story was finished that day.
  final bool isCompleted;

  Map<String, dynamic> toJson() => {
    'day': day,
    'step': step,
    'completed': isCompleted,
  };
}

/// One question the child answered in a story (requirement 11.1).
class StoryAnswerRecord {
  const StoryAnswerRecord({
    required this.storyId,
    required this.step,
    required this.day,
    required this.isFirstTry,
  });

  factory StoryAnswerRecord.fromJson(Map<String, dynamic> json) {
    return StoryAnswerRecord(
      storyId: json['storyId'] as String,
      step: json['step'] as int,
      day: json['day'] as String,
      isFirstTry: json['firstTry'] as bool,
    );
  }

  final String storyId;

  /// The page of the question, counted from 0.
  final int step;

  /// The day as text, like "2026-12-17".
  final String day;

  /// True when the first choice was correct, false when the child found it
  /// after trying again.
  final bool isFirstTry;

  Map<String, dynamic> toJson() => {
    'storyId': storyId,
    'step': step,
    'day': day,
    'firstTry': isFirstTry,
  };
}
