/// Where the child is inside one sign situation, in order.
enum SignStep { watch, meaning, reply, result }

/// Where the child stopped in the signs, so they can go on from the same
/// situation and question on the same day (requirement 4.2).
class SignProgress {
  const SignProgress({
    required this.day,
    required this.situationId,
    required this.step,
    this.wrongOptions = const {},
    this.isCompleted = false,
  });

  factory SignProgress.fromJson(Map<String, dynamic> json) {
    return SignProgress(
      day: json['day'] as String,
      situationId: json['situationId'] as String,
      step: SignStep.values.byName(json['step'] as String),
      wrongOptions: (json['wrong'] as List<dynamic>).cast<int>().toSet(),
      isCompleted: json['completed'] as bool,
    );
  }

  /// The day as text, like "2026-12-17".
  final String day;
  final String situationId;
  final SignStep step;

  /// The faded options of the current question. They stay faded after coming
  /// back, so a wrong option cannot be chosen twice (4.3).
  final Set<int> wrongOptions;

  /// True when all the situations were finished that day.
  final bool isCompleted;

  Map<String, dynamic> toJson() => {
    'day': day,
    'situationId': situationId,
    'step': step.name,
    'wrong': wrongOptions.toList(),
    'completed': isCompleted,
  };
}

/// One question the child answered in the signs (requirement 11.1).
class SignAnswerRecord {
  const SignAnswerRecord({
    required this.situationId,
    required this.question,
    required this.day,
    required this.isFirstTry,
  });

  factory SignAnswerRecord.fromJson(Map<String, dynamic> json) {
    return SignAnswerRecord(
      situationId: json['situationId'] as String,
      question: SignStep.values.byName(json['question'] as String),
      day: json['day'] as String,
      isFirstTry: json['firstTry'] as bool,
    );
  }

  final String situationId;

  /// [SignStep.meaning] or [SignStep.reply].
  final SignStep question;

  /// The day as text, like "2026-12-17".
  final String day;

  /// True when the first choice was correct, false when the child found it
  /// after trying again.
  final bool isFirstTry;

  Map<String, dynamic> toJson() => {
    'situationId': situationId,
    'question': question.name,
    'day': day,
    'firstTry': isFirstTry,
  };
}
