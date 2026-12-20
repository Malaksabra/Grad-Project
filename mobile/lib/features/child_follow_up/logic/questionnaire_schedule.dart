import '../models/session_evaluation.dart';

/// When the parents are asked the questionnaire.
///
/// The first time is open on any day, as a starting point to compare with.
/// After that it opens once around the end of each month: in the last week,
/// and for one more week in case the parents were late. A month end right
/// after the last answers is skipped, as little can change in a few days.
class QuestionnaireSchedule {
  const QuestionnaireSchedule._();

  static const int _openDays = 7;
  static const int _minDaysBetween = 14;

  /// The first day of the month to answer about on [today], or null if there
  /// is nothing to answer now. [lastAnswer] is the day of the latest answers.
  static DateTime? monthToAnswer(DateTime today, DateTime? lastAnswer) {
    if (lastAnswer == null) return DateTime(today.year, today.month);
    final openMonth = _openMonth(today);
    if (openMonth == null) return null;
    return _isLongAfter(lastAnswer, _openingDay(openMonth)) ? openMonth : null;
  }

  /// The next day it opens after [today], when nothing is open now.
  static DateTime nextOpening(DateTime today, DateTime lastAnswer) {
    var month = DateTime(today.year, today.month);
    while (!_openingDay(month).isAfter(today) ||
        !_isLongAfter(lastAnswer, _openingDay(month))) {
      month = DateTime(month.year, month.month + 1);
    }
    return _openingDay(month);
  }

  static bool _isLongAfter(DateTime lastAnswer, DateTime opening) {
    final earliest = DateTime(
      lastAnswer.year,
      lastAnswer.month,
      lastAnswer.day + _minDaysBetween,
    );
    return !opening.isBefore(earliest);
  }

  static DateTime? _openMonth(DateTime today) {
    final thisMonth = DateTime(today.year, today.month);
    if (!dateOnly(today).isBefore(_openingDay(thisMonth))) return thisMonth;
    if (today.day <= _openDays) return DateTime(today.year, today.month - 1);
    return null;
  }

  // Day 0 of the next month is the last day of this one.
  static DateTime _openingDay(DateTime month) {
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    return DateTime(month.year, month.month, lastDay - _openDays + 1);
  }
}
