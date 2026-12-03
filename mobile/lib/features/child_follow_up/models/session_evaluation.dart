/// The skills a specialist can rate after a session. They match the main
/// sections of the app, so the monthly report can put the child's practice
/// at home next to the progress in the sessions.
enum SessionSkill {
  expressingNeeds('التعبير عن الاحتياجات'),
  emotionsAndSigns('فهم المشاعر والإشارات'),
  socialSkills('المهارات الاجتماعية'),
  routinesAndSelfReliance('الروتين والاعتماد على النفس');

  const SessionSkill(this.label);

  final String label;
}

/// How a skill went in the session.
enum SkillRating {
  improved('اتحسّن'),
  same('زي ما هو'),
  needsMoreWork('محتاج شغل أكتر');

  const SkillRating(this.label);

  final String label;
}

/// How the child took part in the session.
enum ChildCooperation {
  good('كويس'),
  medium('متوسط'),
  hard('صعب');

  const ChildCooperation(this.label);

  final String label;
}

/// One evaluation of a therapy session, entered on the mother's phone.
class SessionEvaluation {
  const SessionEvaluation({
    required this.id,
    required this.date,
    required this.ratings,
    this.cooperation,
    this.homeFocus = const {},
    this.note = '',
  });

  /// Built from the time it was first saved, so it never changes on edit.
  final String id;

  /// The day of the session only, without the time.
  final DateTime date;

  /// The skills worked on in the session, each with its rating.
  final Map<SessionSkill, SkillRating> ratings;

  final ChildCooperation? cooperation;

  /// The skills the specialist suggests practicing at home.
  final Set<SessionSkill> homeFocus;

  final String note;

  Map<String, Object?> toJson() => {
    'id': id,
    'date': dateKey(date),
    'ratings': {
      for (final entry in ratings.entries) entry.key.name: entry.value.name,
    },
    'cooperation': cooperation?.name,
    'homeFocus': [for (final skill in homeFocus) skill.name],
    'note': note,
  };

  factory SessionEvaluation.fromJson(Map<String, Object?> json) {
    final savedRatings = json['ratings'] as Map<String, Object?>? ?? {};
    final savedFocus = json['homeFocus'] as List<Object?>? ?? [];

    return SessionEvaluation(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      ratings: {
        for (final entry in savedRatings.entries)
          if (_byName(SessionSkill.values, entry.key) case final skill?)
            if (_byName(SkillRating.values, entry.value) case final rating?)
              skill: rating,
      },
      cooperation: _byName(ChildCooperation.values, json['cooperation']),
      homeFocus: {
        for (final name in savedFocus)
          if (_byName(SessionSkill.values, name) case final skill?) skill,
      },
      note: json['note'] as String? ?? '',
    );
  }
}

/// The day of [moment] as text, like "2026-12-02". Only the day is kept, so
/// the session date does not move with the time zone or the hour of saving.
String dateKey(DateTime moment) {
  final month = moment.month.toString().padLeft(2, '0');
  final day = moment.day.toString().padLeft(2, '0');
  return '${moment.year}-$month-$day';
}

/// [moment] without its time, so two moments on the same day are equal.
DateTime dateOnly(DateTime moment) =>
    DateTime(moment.year, moment.month, moment.day);

// Names that are unknown (for example, from an older version) are skipped
// instead of failing the whole list.
T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
