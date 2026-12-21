/// The words of the parents' notifications (group 13), in one place.
///
/// They speak to the parents only and never show anything meant for the
/// child (13.1).
class NotificationTexts {
  const NotificationTexts._();

  // The Android channel, shown in the phone's settings for the app.
  static const String channelName = 'تذكيرات الأهل';
  static const String channelDescription =
      'تذكير باختيار لعبة الأسبوع، وبالاستبيان، وبجاهزية التقرير الشهري';

  // 13.2 (a): Friday evening, when next week's game is not chosen yet.
  static const String weeklyGameTitle = 'لعبة الأسبوع الجاي';
  static const String weeklyGameBody =
      'لسه ما اخترتوش لعبة الأسبوع الجاي. اختاروها النهارده عشان تظهر لطفلكم '
      'من بكرة السبت، ولو ما اخترتوش التطبيق هيختار اللعبة اللي بعدها.';

  // The first questionnaire, in the first week after the app was opened.
  static const String firstQuestionnaireTitle = 'أسئلة عن طفلكم';
  static String firstQuestionnaireBody(int daysLeft) => switch (daysLeft) {
    <= 1 =>
      'آخر يوم النهارده! جاوبوا على أسئلة البداية عن طفلكم عشان نقدر '
          'نتابع تقدمه من أول يوم.',
    2 =>
      'فاضل يومين على نهاية الأسبوع الأول. جاوبوا على أسئلة البداية عن '
          'طفلكم.',
    _ =>
      'فاضل $daysLeft أيام على نهاية الأسبوع الأول. خدوا دقايق وجاوبوا على '
          'أسئلة البداية عن طفلكم.',
  };

  // 13.2 (b): the monthly questionnaire around the end of each month.
  static const String monthlyQuestionnaireTitle = 'استبيان الشهر';
  static const String monthlyQuestionnaireOpens =
      'استبيان الشهر متاح دلوقتي. جاوبوا عليه عشان يدخل في التقرير الشهري.';
  static const String monthlyQuestionnaireLastDay =
      'النهارده آخر يوم في الشهر. لسه ممكن تجاوبوا على استبيان الشهر عشان يدخل في '
      'التقرير.';
  static const String monthlyQuestionnaireLate =
      'فاضل كام يوم وبعدها يقفل استبيان الشهر اللي فات. جاوبوا عليه لو لسه '
      'ما جاوبتوش.';

  // 13.2 (c): the AI monthly report is ready.
  static const String reportReadyTitle = 'التقرير الشهري جاهز';
  static const String reportReadyBody =
      'تقرير الشهر اتعمل. افتحوا "متابعة طفلي" عشان تشوفوه.';

  // The switch in the parents' settings (13.3).
  static const String settingsSection = 'الإشعارات';
  static const String switchTitle = 'إشعارات الأهل';
  static const String switchOn =
      'هتوصلكم تذكيرات بلعبة الأسبوع والاستبيان والتقرير الشهري';
  static const String switchOff = 'مش هيوصلكم أي إشعار من التطبيق';
  static const String permissionDenied =
      'الإشعارات مقفولة من إعدادات الموبايل. افتحوها من إعدادات التطبيق في '
      'الموبايل.';
}
