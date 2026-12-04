/// The calendar day of [moment] as text, like "2026-11-07". Used to know if
/// the child already finished the game today.
String dayKey(DateTime moment) {
  final month = moment.month.toString().padLeft(2, '0');
  final day = moment.day.toString().padLeft(2, '0');
  return '${moment.year}-$month-$day';
}

/// The Saturday that starts the week of [moment], as a day key like
/// "2026-11-07". The games week runs from Saturday to Friday.
String weekKey(DateTime moment) {
  final day = DateTime(moment.year, moment.month, moment.day);
  // DateTime.saturday is 6, so Saturday gives 0 and Friday gives 6.
  final daysSinceSaturday = (day.weekday - DateTime.saturday) % 7;
  return dayKey(DateTime(day.year, day.month, day.day - daysSinceSaturday));
}
