import '../communication/gendered_text.dart';

/// The Arabic texts of the parents' monthly questionnaire. The questions
/// themselves are in models/home_questionnaire.dart, next to their answers.
class QuestionnaireTexts {
  const QuestionnaireTexts._();

  // The invitation on the first launch, and the reminder after it.
  static const GenderedText inviteTitle = GenderedText(
    boy: 'طفلك عامل إيه دلوقتي؟',
    girl: 'طفلتك عاملة إيه دلوقتي؟',
  );
  static const GenderedText inviteBody = GenderedText(
    boy:
        'جاوبوا على كام سؤال قبل ما يبدأ، عشان نشوف هيتحسن قد إيه. حوالي 4 دقايق.',
    girl:
        'جاوبوا على كام سؤال قبل ما تبدأ، عشان نشوف هتتحسن قد إيه. حوالي 4 دقايق.',
  );
  static const String inviteStart = 'نبدأ دلوقتي';
  static const String inviteLater = 'بعدين';
  static const String inviteWhere =
      'هتلاقوا الأسئلة في أي وقت في صفحة الأهل، في «طفلي في البيت».';
  static const GenderedText reminder = GenderedText(
    boy: 'لسه ماجاوبتوش على أسئلة البداية. 4 دقايق نعرف فيهم طفلك عامل إيه.',
    girl: 'لسه ماجاوبتوش على أسئلة البداية. 4 دقايق نعرف فيهم طفلتك عاملة إيه.',
  );

  static String monthReminder(String month) =>
      'أسئلة $month جاهزة. 4 دقايق نشوف فيهم إيه اللي اتغيّر.';

  // On the page of the questions, and its card on the parents' Home.
  static const String sectionTitle = 'طفلي في البيت';
  static const String cardNote = 'أسئلة كل شهر';
  static const GenderedText firstTime = GenderedText(
    boy:
        'جاوبوا أول مرة عشان نعرف نقطة البداية، وبعدها كل آخر شهر نشوف إيه اللي اتغيّر في حياته.',
    girl:
        'جاوبوا أول مرة عشان نعرف نقطة البداية، وبعدها كل آخر شهر نشوف إيه اللي اتغيّر في حياتها.',
  );
  static String monthIsOpen(String month) => 'أسئلة $month جاهزة.';
  static String nextTime(String date) => 'الأسئلة الجاية: $date';
  static const String start = 'جاوبوا على الأسئلة';
  static const String previous = 'الإجابات اللي فاتت';
  static const String startingPoint = 'نقطة البداية';

  // The questions pages.
  static const String formTitle = 'أسئلة الشهر';
  static const GenderedText intro = GenderedText(
    boy: 'اختاروا اللي بتشوفوه منه في حياته اليومية، مش في التطبيق.',
    girl: 'اختاروا اللي بتشوفوه منها في حياتها اليومية، مش في التطبيق.',
  );
  static String step({required int number, required int total}) =>
      '$number من $total';
  static const String changeQuestion = 'عامةً، مقارنةً بالشهر اللي فات؟';
  static const String lastPageTitle = 'آخر حاجة';
  static const GenderedText favoriteQuestion = GenderedText(
    boy: 'إيه أكتر حاجة حبها في التطبيق؟',
    girl: 'إيه أكتر حاجة حبتها في التطبيق؟',
  );
  static const String focusQuestion = 'نركّز على إيه الشهر الجاي؟';
  static const String noteQuestion = 'لاحظتوا حاجة جديدة؟ (اختياري)';
  static const String next = 'اللي بعده';
  static const String back = 'اللي قبله';
  static const String save = 'احفظوا الإجابات';
  static const String saved = 'اتحفظت الإجابات';
  static const String leaveQuestion =
      'لو خرجتوا دلوقتي، الإجابات دي مش هتتحفظ.';
  static const String stay = 'نكمّل';
  static const String leave = 'خروج';

  // The answers page.
  static const String edit = 'تعديل';
  static const String generalChange = 'مقارنةً بالشهر اللي فات';
  static String before(String answer) => 'المرة اللي فاتت: $answer';
  static const String favorite = 'أكتر حاجة محبوبة';
  static const String nextFocus = 'التركيز الشهر الجاي';
  static const String note = 'ملاحظة';
  static const String notDiagnosis =
      'دي ملاحظاتكم في البيت، مش تشخيص، ومش بديل عن الأخصائي.';
}
