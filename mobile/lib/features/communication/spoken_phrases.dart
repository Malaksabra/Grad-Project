import 'communication_data.dart';
import 'communication_texts.dart';
import 'screens/pain_screens.dart';
import 'signs_data.dart';

/// Every sentence the communication pages can read out loud to a boy, built
/// from the same data the pages use. Each one should have a recorded clip in
/// assets/audio/speech/; test/features/communication/spoken_phrases_test.dart
/// checks that.
List<String> spokenPhrases() {
  final phrases = <String>{
    // What the teddy says on the signs page.
    CommunicationTexts.teddyWatch.boy,
    CommunicationTexts.teddyMeaning,
    CommunicationTexts.teddyReply.boy,
    CommunicationTexts.teddyResult.boy,
    CommunicationTexts.teddyFinished,
    // After "say it", and while mama is called.
    CommunicationTexts.sentencePraise,
    CommunicationTexts.mama,
    CommunicationTexts.calmGuidance,
  };

  // What happens after a reply that does not fit.
  for (final situation in signSituations) {
    for (final reply in situation.replyOptions) {
      final outcome = reply.outcome;
      if (outcome != null) phrases.add(outcome);
    }
  }

  // "What I want": the teddy hint, then every card with and without "please".
  // The pain category shows the body figure instead of its cards.
  for (final category in needCategories) {
    phrases.add(category.teddyHint.boy);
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
