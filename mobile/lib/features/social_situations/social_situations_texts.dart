// Arabic texts of the social situations section, kept in one place.
class SocialSituationsTexts {
  const SocialSituationsTexts._();

  static const String sectionTitle =
      '\u0627\u0644\u0645\u0648\u0627\u0642\u0641 \u0627\u0644\u0627\u062C\u062A\u0645\u0627\u0639\u064A\u0629';

  static String progress({required int completed, required int total}) {
    return '\u062E\u0644\u0651\u0635\u062A $completed \u0645\u0646 $total';
  }
}
