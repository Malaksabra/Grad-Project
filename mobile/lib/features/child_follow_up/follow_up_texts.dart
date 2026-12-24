import 'logic/monthly_report.dart';

/// All the Arabic texts of the follow-up feature, in one place.
class FollowUpTexts {
  const FollowUpTexts._();

  static const String homeHeading = 'متابعة طفلي';
  static const String sessionsTitle = 'جلسات العلاج';
  static const String addEvaluation = 'سجّل تقييم الجلسة';
  static const String noSessionsYet = 'لسه مفيش تقييمات جلسات';
  static const String sessionsHint =
      'بعد كل جلسة، سجّلوا اشتغلتوا على إيه والطفل عامل إيه. '
      'هتلاقوا كل التقييمات هنا.';
  static const String previousSessions = 'التقييمات اللي فاتت';
  static const String reportTitle = 'التقرير الشهري';
  static const String reportNote = 'النجوم والتقدّم في الشهر';
  static const String previousMonth = 'الشهر اللي فات';
  static const String nextMonth = 'الشهر اللي بعده';
  static const String reportLoading = 'بنجهّز التقرير…';
  static const String noActivityThisMonth = 'مفيش نشاط متسجّل في الشهر ده.';
  static const String starsThisMonth = 'النجوم في الشهر ده';
  static const String firstMonth = 'ده أول شهر، فمفيش شهر قبله نقارن بيه.';
  static const String noImprovedSections =
      'مفيش قسم اتحسّن عن الشهر اللي فات.';
  static const String noPracticeInSection = 'لسه متمرّنش هنا الشهر ده';

  static const List<String> _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Like "ديسمبر 2026".
  static String monthTitle(DateTime month) =>
      '${_months[month.month - 1]} ${month.year}';

  static String previousStarsLine(int stars) => 'الشهر اللي فات: $stars';

  static String improvedLine(List<String> sections) =>
      'اتحسّن في: ${sections.join('، ')}';

  static String sectionStars(int stars) => 'النجوم: $stars';

  /// Like "صح من أول مرة: 75%".
  static String rateLine(String label, double rate) =>
      '$label: ${(rate * 100).round()}%';

  static String trendLabel(SectionTrend trend) => switch (trend) {
    SectionTrend.improved => 'اتحسّن',
    SectionTrend.same => 'زي ما هو',
    SectionTrend.declined => 'أقل من اللي فات',
    SectionTrend.noComparison => '',
  };

  static const String formTitle = 'تقييم الجلسة';
  static const String editFormTitle = 'تعديل تقييم الجلسة';
  static const String sessionDate = 'تاريخ الجلسة';
  static const String changeDate = 'تغيير';
  static const String today = 'النهارده';
  static const String skillsQuestion = 'اشتغلتوا على إيه في الجلسة؟';
  static const String skillsHint = 'اختار مهارة أو أكتر، وقيّم كل واحدة.';
  static const String cooperationQuestion = 'تفاعل الطفل في الجلسة';
  static const String homeFocusQuestion =
      'نركّز على إيه في البيت الفترة الجاية؟';
  static const String noteQuestion = 'ملاحظة قصيرة';
  static const String optional = '(اختياري)';
  static const String save = 'حفظ التقييم';
  static const String saved = 'اتحفظ التقييم';
  static const String delete = 'مسح التقييم';
  static const String deleteQuestion = 'متأكد إنك عايز تمسح التقييم ده؟';
  static const String cancel = 'لا';
  static const String confirmDelete = 'امسح';

  /// "Last session" line on the Home card, from [lastSession] to [today].
  static String lastSessionLine(DateTime? lastSession, DateTime today) {
    if (lastSession == null) return noSessionsYet;
    // Counted in UTC, so a summer-time change does not make a day 23 hours.
    final days = _utcDay(today).difference(_utcDay(lastSession)).inDays;
    return 'آخر جلسة: ${_daysAgo(days)}';
  }

  static DateTime _utcDay(DateTime moment) =>
      DateTime.utc(moment.year, moment.month, moment.day);

  static String _daysAgo(int days) {
    if (days <= 0) return 'النهارده';
    if (days == 1) return 'امبارح';
    if (days == 2) return 'من يومين';
    if (days <= 10) return 'من $days أيام';
    return 'من $days يوم';
  }
}
