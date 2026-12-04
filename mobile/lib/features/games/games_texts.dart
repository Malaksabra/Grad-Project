// Arabic texts of the games section, kept in one place.
class GamesTexts {
  const GamesTexts._();

  // Games list page.
  static const String sectionTitle = 'الألعاب';
  static const String sectionSubtitle = 'ألعب وأفكّر';
  static const String memoryCardsTitle = 'Memory cards';
  static const String puzzleTitle = 'Puzzle';
  static const String oddOneOutTitle = 'Odd one out';
  static const String circuitTitle = 'Connect circuit';
  static const String colorCodeTitle = 'Guess color code';

  // Levels page.
  static const String levelsGuide =
      'جرّبوا أي مستوى. التجربة مش بتتحسب من نجوم الطفل ولا من وقته.';
  static const String levelsTitle = 'المستويات';
  static const String levelsHelp =
      'اضغطوا على المستوى عشان تجرّبوه. ولو اللعبة مفتوحة للطفل الأسبوع ده، زرار "مستوى الطفل" بيحدد المستوى اللي هيلعبه.';
  static const String chooseForChild = 'مستوى الطفل';
  static const String chosenForChild = 'ده مستوى الطفل';

  // The names of the three levels, in order.
  static const List<String> levelNames = ['الأول', 'التاني', 'التالت'];

  static String levelTitle(int index) => 'المستوى ${levelNames[index]}';

  // Example: "6 كروت  ·  " and then the time, which is drawn with the timer
  // picture.
  static String cardsCount(int cards) => '$cards كروت';
  static String piecesCount(int pieces) => '$pieces قطع';
  static String roundsCount(int rounds) => '$rounds جولات';
  static String tilesCount(int tiles) => '$tiles مربع';
  static String codeSummary(int colors, int attempts) =>
      '$colors ألوان، $attempts محاولات';
  static const String summarySeparator = '  ·  ';

  // Screen reader labels of the levels page.
  static String tryLevelLabel(int index) => 'جرّب المستوى ${levelNames[index]}';
  static String chooseLevelLabel(int index) =>
      'اختيار المستوى ${levelNames[index]} للطفل';

  // The parent's plan panel on the games list page.
  static const String planTitle = 'ألعاب الطفل';
  static const String weeklyGameLabel = 'لعبة الأسبوع';
  static const String weeklyGameNote =
      'لعبة الأسبوع مش بتتغيّر لحد آخر الأسبوع (الجمعة). تقدروا تغيّروا المستوى بس.';
  static const String extraGameLabel = 'لعبة زيادة';
  static const String extraGameNote =
      'لو حاسّين إن الطفل محتاج لعبة تانية، افتحوها وهتفضل مفتوحة لآخر الأسبوع.';
  static const String noExtraGame = 'مفيش لعبة زيادة.';
  static const String closeExtraGame = 'قفل اللعبة الزيادة';
  static const String todayTimeLabel = 'وقت اللعب النهاردة';
  static String todayTimeSummary(String left, String limit) =>
      'فاضل $left من $limit';
  static const String addFiveMinutes = '+ 5 دقايق';
  static const String addTimeNote = 'الوقت الزيادة للنهاردة بس.';
  static const String nextWeekGameLabel = 'لعبة الأسبوع الجاي';
  static String nextWeekAutomatic(String game) =>
      'لو مختارتوش، هتبقى $game تلقائي يوم السبت.';
  static const String tryGamesTitle = 'جرّبوا الألعاب';
  static String levelChipLabel(int index) => 'المستوى ${levelNames[index]}';

  // Shown when the child comes back to a level left in the middle today.
  static const String messageResume =
      'كمّل من المكان اللي وقفت فيه. الوقت هيكمّل لما تلعب.';

  // Memory game page.
  static const String gameGuide = 'نقلب كارتين ونشوف لو زي بعض. خدنا وقتنا.';
  static const String gameTitle = 'نلاقي الكروت اللي زي بعض';
  static const String messageStart = 'الوقت بيبدأ لما تقلب أول كارت.';
  static const String messageFlipSecond = 'اقلب كارت تاني.';
  static const String messageMatch = 'زوج حلو!';
  static const String messageNoMatch = 'مش زي بعض. نجرّب تاني، مفيش مشكلة.';

  // Puzzle game page.
  static const String puzzleGuide =
      'نختار قطعة وبعدين قطعة تانية، ونبدّلهم لحد ما الصورة تتظبط.';
  static const String puzzleGameTitle = 'نركّب الصورة';
  static const String puzzleMessageStart = 'الوقت بيبدأ لما تختار أول قطعة.';
  static const String puzzleMessageSecond = 'اختار قطعة تانية عشان تتبدّل.';
  static const String puzzleMessageSwapped = 'كمّل، إنت بتقرّب!';
  static const String puzzleMessageCancel = 'تمام، اختار قطعة تانية.';

  // "Connect the circuit" game page.
  static const String circuitGuide =
      'نلف المربعات عشان الكهربا توصل من الدايرة الزرقا للّمبة.';
  static const String circuitGameTitle = 'نوصّل الكهربا';
  static const String circuitMessageStart = 'اضغط على مربع عشان تلفّه.';
  static const String circuitMessageTurned = 'كمّل لفّ لحد ما اللمبة تنوّر.';
  static const String circuitTileLabel = 'لفّ المربع';

  // "Guess the color code" game page.
  static const String codeGuide = 'نحط ألوان ونضغط "جرّب"، والعلامات بتساعدنا.';
  static const String codeGameTitle = 'الألوان المستخبية';
  static const String codeMessageStart = 'اختار لون من تحت عشان تحطّه في الصف.';
  static const String codeMessageKeepGoing = 'كمّل الصف.';
  static const String codeMessageRowFull = 'الصف كمل. اضغط "جرّب".';
  static const String codeMessageRemoved = 'تمام، اختار لون تاني.';
  static String codeMessageChecked(int right) => right == 0
      ? 'مفيش لون في مكانه. نجرّب ألوان تانية.'
      : '$right في مكانهم الصح. كمّل!';
  static const String codeConfirm = 'جرّب';
  static const String codeOutOfGuesses = 'المحاولات خلصت. مفيش مشكلة!';
  static const String codeWas = 'الألوان كانت:';
  static const String hintRight = 'صح';
  static const String hintElsewhere = 'في مكان تاني';
  static const String hintMissing = 'مش موجود';
  static const List<String> colorNames = [
    'أحمر',
    'أصفر',
    'أزرق',
    'أخضر',
    'برتقالي',
    'بنفسجي',
  ];

  // "Pick the different one" game page.
  static const String oddGuide = 'ندوّر على الصورة المختلفة ونضغط عليها.';
  static const String oddGameTitle = 'مين المختلف؟';
  static const String oddMessageStart = 'اضغط على الصورة المختلفة.';
  static const String oddMessageCorrect = 'برافو! ده المختلف.';
  static const String oddMessageWrong = 'مش دي. جرّب تاني، مفيش مشكلة.';
  static String roundOf(int round, int rounds) => 'الجولة $round من $rounds';

  // End of the game.
  static const String won = 'خلصت! برافو';
  static const String timeUp = 'الوقت خلص. مفيش مشكلة!';
  static const String tryAgainQuestion = 'نجرّب تاني؟';
  static const String playAgain = 'نلعب تاني';
  static const String tryAgain = 'نجرّب تاني';
  static const String exit = 'خروج';

  // The child's games page.
  static const String childGuide = 'اختار لعبة ونلعب!';
  static const String timeLeftLabel = 'وقت اللعب الباقي';

  // The child's page after today's play time is over.
  static const String childDoneTitle = 'خلص وقت اللعب النهاردة! برافو';
  static const String childDoneSubtitle = 'هنلعب تاني بكرة.';

  // Shared.
  static const String back = 'رجوع';
}
