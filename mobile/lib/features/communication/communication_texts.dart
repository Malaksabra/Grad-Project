import 'gendered_text.dart';

// Arabic texts of the communication section, kept in one place. Texts that
// speak to the child, or that the child says, have a boy and a girl version
// when the words differ.
class CommunicationTexts {
  const CommunicationTexts._();

  // Home page.
  static const String sectionTitle = 'التواصل';
  static const String whatIWant = 'أقول نفسي في إيه';
  static const String signs = 'الإشارات';

  // Categories of "what I want".
  static const String foodAndDrink = 'أكل وشرب';
  static const String toys = 'ألعاب';
  static const String places = 'أماكن';
  static const String comfort = 'راحة';
  static const String askForHelp = 'أطلب مساعدة';
  static const String tellPain = 'أقول إيه بيوجعني';

  // Sentence parts and buttons.
  static const GenderedText iWant = GenderedText(
    boy: 'أنا عايز',
    girl: 'أنا عايزة',
  );
  static const GenderedText pickCard = GenderedText(
    boy: 'اختار كارت',
    girl: 'اختاري كارت',
  );
  static const String please = 'لو سمحت';
  static const String painTail = 'بتوجعني';
  static const String painTailMasculine = 'بيوجعني';
  static const GenderedText sayIt = GenderedText(boy: 'قول', girl: 'قولي');
  static const String tellMama = 'أقول لماما';
  static const String sound = 'صوت';
  static const GenderedText listen = GenderedText(boy: 'اسمع', girl: 'اسمعي');
  static const String anotherThing = 'حاجة تانية';
  static const String again = 'نعيد';

  // What the teddy says.
  static const GenderedText teddyNeeds = GenderedText(
    boy: 'دوس على الكارت اللي عايزه، وبعدين دوس قول.',
    girl: 'دوسي على الكارت اللي عايزاه، وبعدين دوسي قولي.',
  );
  static const GenderedText teddyHelp = GenderedText(
    boy: 'اختار إزاي أقدر أساعدك.',
    girl: 'اختاري إزاي أقدر أساعدك.',
  );
  static const GenderedText teddyPain = GenderedText(
    boy: 'قولي فين بيوجعك.',
    girl: 'قوليلي فين بيوجعك.',
  );

  // Praise after the child says a sentence. It fits a boy and a girl alike.
  static const String sentencePraise = 'برافو! جملة جميلة.';

  /// The sentence and then the praise, read aloud in one go so the praise
  /// never cuts the sentence off. Each line is a recording of its own.
  static String sentenceThenPraise(String sentence) {
    return '$sentence\n$sentencePraise';
  }

  // "My pain" pages.
  static const GenderedText pickPainArea = GenderedText(
    boy: 'دوس على المكان اللي بيوجعك',
    girl: 'دوسي على المكان اللي بيوجعك',
  );
  static const GenderedText pickPainPartAndLevel = GenderedText(
    boy: 'اختار المكان وقد إيه',
    girl: 'اختاري المكان وقد إيه',
  );

  // Calling mama, and calming down while waiting for her.
  static const String mamaIsComing = 'بننادي ماما...';
  static const String breatheIn = 'ناخد نفس طويل...';
  static const String breatheOut = 'ونطلّعه بالراحة...';
  static const String calmGuidance =
      'نتنفس بالراحة مع الدبدوب: ناخد نفس طويل، ونطلّعه بالراحة.';
  static const String holdToClose = 'ماما: اضغطي ضغطة طويلة للإغلاق';

  static const String mama = 'ماما!';

  /// Each line is a recording of its own.
  static String callMama(String sentence) => '$mama\n$sentence';

  static String progress({required int completed, required int total}) {
    return 'خلّصت $completed من $total';
  }

  // Signs page.
  static const String stepWatch = 'أتفرج';
  static const String stepUnderstand = 'أفهم';
  static const String stepReply = 'أرد';

  static const GenderedText teddyWatch = GenderedText(
    boy: 'اتفرج كويس على اللي بيحصل.',
    girl: 'اتفرجي كويس على اللي بيحصل.',
  );
  static const String teddyMeaning = 'الإشارة دي معناها إيه؟';
  static const GenderedText teddyReply = GenderedText(
    boy: 'دلوقتي ترد بإيه؟',
    girl: 'دلوقتي تردي بإيه؟',
  );
  static const GenderedText teddyResult = GenderedText(
    boy: 'شوف إيه اللي حصل بعد ردك.',
    girl: 'شوفي إيه اللي حصل بعد ردك.',
  );
  static const String teddyFinished = 'برافو! خلّصت كل المواقف.';

  static const GenderedText watchHint = GenderedText(
    boy: 'بيفكر...',
    girl: 'بتفكر...',
  );
  static const GenderedText play = GenderedText(boy: 'شغّل', girl: 'شغّلي');
  static const String pause = 'إيقاف';
  static const String replay = 'تاني';

  static const String goReply = 'أرد عليه';
  static const String seeResult = 'أشوف النتيجة';
  static const String nextSituation = 'الموقف اللي بعده';
  static const String finish = 'خلّصت';
  static const String allDone = 'برافو! عرفت كل الإشارات.';

  static const GenderedText replyQuestion = GenderedText(
    boy: 'هترد بإيه؟',
    girl: 'هتردي بإيه؟',
  );
  static const String correct = 'صح، برافو!';
  static const GenderedText tryAgain = GenderedText(
    boy: 'جرّب تاني',
    girl: 'جرّبي تاني',
  );
  static const String tryAgainTogether = 'نجرّب تاني';

  static String meaningQuestion(String sign) => 'يعني إيه $sign؟';
  static String meaningIs(String meaning) => 'يعني: $meaning';

  static String situationOf({required int number, required int total}) {
    return 'الموقف $number من $total';
  }
}
