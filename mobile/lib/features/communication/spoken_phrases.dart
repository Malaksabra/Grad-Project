import 'communication_data.dart';
import 'communication_texts.dart';
import 'screens/pain_screens.dart';

/// Every sentence the communication pages can read out loud, built from the
/// same data the pages use. Each one should have a recorded clip in
/// assets/audio/speech/; test/features/communication/spoken_phrases_test.dart
/// checks that.
List<String> spokenPhrases() {
  final phrases = <String>{
    // What the teddy says on the signs page.
    CommunicationTexts.teddyWatch,
    CommunicationTexts.teddyMeaning,
    CommunicationTexts.teddyReply,
    CommunicationTexts.teddyResult,
    CommunicationTexts.teddyFinished,
  };

  // "What I want": the teddy hint, then every card with and without "please".
  // The pain category shows the body figure instead of its cards.
  for (final category in needCategories) {
    phrases.add(category.teddyHint);
    if (category.title == CommunicationTexts.tellPain) continue;
    for (final item in category.items) {
      phrases.add(category.sentenceFor(item, isPolite: false));
      phrases.add(category.sentenceFor(item, isPolite: true));
    }
  }

  // "My pain": every body part with every level.
  for (final area in painAreas) {
    for (final part in area.parts) {
      for (final level in painLevels) {
        phrases.add(painSentence(part, level));
      }
    }
  }

  return phrases.toList();
}
