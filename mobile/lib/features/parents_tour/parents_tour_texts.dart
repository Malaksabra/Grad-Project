import '../communication/gendered_text.dart';

/// All the Arabic texts of the parents' tour, in one place.
class ParentsTourTexts {
  const ParentsTourTexts._();

  static const String next = 'التالي';
  static const String back = 'رجوع';
  static const String skip = 'تخطّي';
  static const String start = 'يلا نبدأ';

  static String pageLabel({required int number, required int total}) =>
      'صفحة $number من $total';

  // 1. Welcome.
  static const String welcomeTitle = 'جولة سريعة في التطبيق';
  static const GenderedText welcomeBody = GenderedText(
    boy:
        'خطوة بخطوة بيساعد طفلك يعبّر عن نفسه، ويتعلّم روتين يومه خطوة بخطوة، '
        'ويفهم المواقف اللي بيقابلها مع الناس. في دقيقة هنوريكم التطبيق بيشتغل إزاي.',
    girl:
        'خطوة بخطوة بيساعد طفلتك تعبّر عن نفسها، وتتعلّم روتين يومها خطوة بخطوة، '
        'وتفهم المواقف اللي بتقابلها مع الناس. في دقيقة هنوريكم التطبيق بيشتغل إزاي.',
  );

  // 2. The child's page.
  static const GenderedText childPageTitle = GenderedText(
    boy: 'صفحة طفلك',
    girl: 'صفحة طفلتك',
  );
  static const GenderedText childPageBody = GenderedText(
    boy:
        'دي الصفحة اللي هتتفتح بعد الجولة. فيها خريطة بتلات أماكن '
        'مفتوحين في أي وقت: "أتكلم" فيه "أقول نفسي في إيه؟" والإشارات، '
        'و"يومي" فيه الروتين اليومي والاعتماد على النفس، '
        'و"ألعب" فيه الألعاب والقصص. وكل ما يخلّص نشاط بياخد نجوم.',
    girl:
        'دي الصفحة اللي هتتفتح بعد الجولة. فيها خريطة بتلات أماكن '
        'مفتوحين في أي وقت: "أتكلم" فيه "أقول نفسي في إيه؟" والإشارات، '
        'و"يومي" فيه الروتين اليومي والاعتماد على النفس، '
        'و"ألعب" فيه الألعاب والقصص. وكل ما تخلّص نشاط بتاخد نجوم.',
  );

  // 3. Opening the parents' area. It is the least obvious step, so it gets a
  // page of its own.
  static const String openParentsTitle = 'إزاي تفتحوا جزء الأهل';
  static const GenderedText openParentsBody = GenderedText(
    boy:
        'على شمال صفحة الطفل فيه شريط صغير. اسحبوه بصباعكم ناحية نص الشاشة، '
        'وبعدين اكتبوا الرقم السري أو استخدموا البصمة. '
        'الضغط عليه بس مش بيفتحه، عشان طفلك مايدخلوش بالغلط.',
    girl:
        'على شمال صفحة الطفل فيه شريط صغير. اسحبوه بصباعكم ناحية نص الشاشة، '
        'وبعدين اكتبوا الرقم السري أو استخدموا البصمة. '
        'الضغط عليه بس مش بيفتحه، عشان طفلتك ماتدخلوش بالغلط.',
  );

  // 4. What the parents' area holds.
  static const String parentsAreaTitle = 'في جزء الأهل هتلاقوا';
  static const GenderedText parentsAreaBody = GenderedText(
    boy: 'كل اللي يساعدكم تتابعوا طفلك:',
    girl: 'كل اللي يساعدكم تتابعوا طفلتك:',
  );
  static const List<GenderedText> parentsAreaPoints = [
    GenderedText(
      boy: 'نجوم طفلك، وأقسام التطبيق علشان تجرّبوها بنفسكم.',
      girl: 'نجوم طفلتك، وأقسام التطبيق علشان تجرّبوها بنفسكم.',
    ),
    GenderedText(
      boy: 'تقييم جلسات العلاج، والتقرير الشهري.',
      girl: 'تقييم جلسات العلاج، والتقرير الشهري.',
    ),
    GenderedText(
      boy: 'استبيان كل شهر، يبيّن طفلك اتحسّن قد إيه.',
      girl: 'استبيان كل شهر، يبيّن طفلتك اتحسّنت قد إيه.',
    ),
    GenderedText(
      boy: 'الإعدادات: الرقم السري، والبصمة، والإشعارات، وبيانات طفلك.',
      girl: 'الإعدادات: الرقم السري، والبصمة، والإشعارات، وبيانات طفلتك.',
    ),
  ];

  // 5. Handing the phone to the child.
  static const String readyTitle = 'جاهزين؟';
  static const GenderedText readyBody = GenderedText(
    boy:
        'إدّوا التليفون لطفلك وخلّوه يختار هو عايز يبدأ بإيه. '
        'الجولة دي مش هتظهر تاني.',
    girl:
        'إدّوا التليفون لطفلتك وخلّوها تختار هي عايزة تبدأ بإيه. '
        'الجولة دي مش هتظهر تاني.',
  );
}
