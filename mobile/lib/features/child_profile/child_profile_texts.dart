import 'models/child_profile.dart';

// Arabic texts of the first-launch questions, kept in one place.
class ChildProfileTexts {
  const ChildProfileTexts._();

  /// Greets the child by name, or as a hero when the parents skipped it.
  static String greeting(ChildProfile? profile) {
    final hero = profile?.gender == ChildGender.girl ? 'بطلة' : 'بطل';
    return 'أهلاً يا ${profile?.name ?? hero}!';
  }

  /// On the parents' page. The app never asks for the parent's own name.
  static const String parentsGreeting = 'أهلاً بيكم!';

  static String daySummary(ChildProfile? profile) {
    final child = profile?.gender == ChildGender.girl ? 'طفلتكم' : 'طفلكم';
    return 'ده ملخّص يوم ${profile?.name ?? child}.';
  }

  static String step({required int number, required int total}) {
    return 'سؤال $number من $total';
  }

  static const String welcome = 'أهلاً بيكم في خطوة بخطوة';

  static const String genderQuestion = 'طفلك ولد ولا بنت؟';
  static const String genderHint = 'علشان نكلّم طفلك بالطريقة الصح.';
  static const String boy = 'ولد';
  static const String girl = 'بنت';
  static const String ageNote = 'التطبيق معمول للأطفال من 6 لـ 12 سنة.';

  static const String nameQuestion = 'اسم طفلك إيه؟';
  static const String optional = 'اختياري';
  static const String nameHint = 'اكتبي الاسم هنا';
  static const String start = 'يلا نبدأ';
  static const String skip = 'تخطّي';
  static const String back = 'رجوع';

  // Editing from the parents' settings.
  static const String section = 'طفلي';
  static const String editTitle = 'بيانات طفلي';
  static const String save = 'احفظ';
  static const String noName = 'من غير اسم';
  static const String notAnswered = 'لسه ماتحددتش';
}
