import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/games/logic/day_key.dart';

void main() {
  test('writes the year, month and day with two digits', () {
    expect(dayKey(DateTime(2026, 11, 7)), '2026-11-07');
    expect(dayKey(DateTime(2026, 1, 31)), '2026-01-31');
  });

  test('the hour does not change the day', () {
    expect(
      dayKey(DateTime(2026, 11, 7, 0, 1)),
      dayKey(DateTime(2026, 11, 7, 23, 59)),
    );
  });

  test('the week starts on Saturday and ends on Friday', () {
    // 2026-11-07 is a Saturday.
    expect(weekKey(DateTime(2026, 11, 7, 0, 1)), '2026-11-07');
    expect(weekKey(DateTime(2026, 11, 8)), '2026-11-07');
    expect(weekKey(DateTime(2026, 11, 13, 23, 59)), '2026-11-07');
    expect(weekKey(DateTime(2026, 11, 14)), '2026-11-14');
    expect(weekKey(DateTime(2026, 11, 6)), '2026-10-31');
  });

  test('a week across a month and a year', () {
    // 2027-01-01 is a Friday, so its week started on 2026-12-26.
    expect(weekKey(DateTime(2027, 1, 1)), '2026-12-26');
  });
}
