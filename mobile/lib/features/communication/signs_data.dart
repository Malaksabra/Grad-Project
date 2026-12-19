import 'gendered_text.dart';

/// Every emoji of the signs page is here, so changing a picture takes one
/// line. Replace them with images once the team has them.
class SignEmojis {
  const SignEmojis._();

  // The card on the home page of the communication section.
  static const String sectionCard = '👋';

  // The characters.
  static const String me = '🧒';
  static const String friend = '🧒';
  static const String mama = '👩';
  static const String thinking = '🤔';

  // The signs.
  static const String wave = '👋';
  static const String smile = '😊';
  static const String stopHand = '✋';
  static const String thumbsUp = '👍';
  static const String waiting = '⏳';
  static const String thanks = '🙏';
}

/// What a character does with its body. The drawn characters of the signs
/// page animate these poses.
enum SignPose { idle, wave, smile, stopHand, thumbsUp, thanks, thinking, sad }

/// The pose for a sign picture. Pictures with no motion of their own, such
/// as "waiting", leave the character standing calmly.
SignPose poseOf(String sign) {
  return switch (sign) {
    SignEmojis.wave => SignPose.wave,
    SignEmojis.smile => SignPose.smile,
    SignEmojis.stopHand => SignPose.stopHand,
    SignEmojis.thumbsUp => SignPose.thumbsUp,
    SignEmojis.thanks => SignPose.thanks,
    SignEmojis.thinking => SignPose.thinking,
    _ => SignPose.idle,
  };
}

/// One picture card, for example "hello" or "wave back".
class SignOption {
  const SignOption(
    this.emoji,
    this.label, {
    this.girlLabel,
    this.outcome,
    this.girlOutcome,
  });

  final String emoji;
  final String label;

  // Only when the words differ for a girl.
  final String? girlLabel;

  // What happens, said gently, after a reply that does not fit (7.3).
  final String? outcome;

  // Only when the words differ for a girl.
  final String? girlOutcome;

  String get currentLabel =>
      GenderedText(boy: label, girl: girlLabel ?? label).current;

  String? get currentOutcome {
    final outcome = this.outcome;
    if (outcome == null) return null;
    return GenderedText(boy: outcome, girl: girlOutcome ?? outcome).current;
  }
}

/// One situation: someone makes a sign, the child says what it means,
/// then picks the sign to answer with.
class SignSituation {
  const SignSituation({
    required this.id,
    required this.sender,
    required this.sign,
    required this.lookCaption,
    required this.signCaption,
    required this.meaningOptions,
    required this.correctMeaning,
    required this.replyOptions,
    required this.correctReply,
    required this.senderReaction,
    required this.successText,
    this.wrongReplyPose = SignPose.sad,
  });

  // Saved with the child's progress and answers, so it must not change.
  final String id;

  final String sender;
  final String sign;

  // The clip shows: first the look, then the sign, then the child thinks.
  final String lookCaption;
  final String signCaption;

  final List<SignOption> meaningOptions;
  final int correctMeaning;
  final List<SignOption> replyOptions;
  final int correctReply;

  // What the sender shows after the child answers.
  final String senderReaction;
  final String successText;

  // How the sender looks after a reply that does not fit.
  final SignPose wrongReplyPose;

  SignOption get meaning => meaningOptions[correctMeaning];
  SignOption get reply => replyOptions[correctReply];
}

/// The situations in order. A new situation is one new item here.
/// Words that differ for a girl are in girlLabel and girlOutcome; the rest
/// sound the same for both.
const List<SignSituation> signSituations = [
  SignSituation(
    id: 'wave',
    sender: SignEmojis.friend,
    sign: SignEmojis.wave,
    lookCaption: 'صاحبك شافك من بعيد.',
    signCaption: 'صاحبك لوّح لك بإيده.',
    meaningOptions: [
      SignOption('🙂', 'أهلاً'),
      SignOption('✋', 'استنى', girlLabel: 'استني'),
      SignOption('😢', 'زعل'),
    ],
    correctMeaning: 0,
    replyOptions: [
      SignOption(SignEmojis.wave, 'ألوّح له'),
      SignOption(
        '🙈',
        'أبص بعيد',
        outcome: 'صاحبك افتكر إنك مش شايفه، وزعل شوية.',
        girlOutcome: 'صاحبك افتكر إنك مش شايفاه، وزعل شوية.',
      ),
      SignOption('🤐', 'أسكت', outcome: 'صاحبك استنى الرد، وزعل شوية.'),
    ],
    correctReply: 0,
    senderReaction: SignEmojis.smile,
    successText: 'لوّحت له وهو فرحان إنك رديت عليه.',
  ),
  SignSituation(
    id: 'smile',
    sender: SignEmojis.friend,
    sign: SignEmojis.smile,
    lookCaption: 'صاحبك بيبص عليك.',
    signCaption: 'صاحبك ابتسم لك.',
    meaningOptions: [
      SignOption('🍽️', 'جوع'),
      SignOption('🙂', 'فرحان'),
      SignOption('😴', 'نوم'),
    ],
    correctMeaning: 1,
    replyOptions: [
      SignOption(SignEmojis.smile, 'أبتسم له'),
      SignOption(
        '😠',
        'أزعق',
        outcome: 'صاحبك اتفاجئ من الصوت العالي، وزعل شوية.',
      ),
      SignOption('🏃', 'أجري', outcome: 'صاحبك فضل لوحده، وزعل شوية.'),
    ],
    correctReply: 0,
    senderReaction: SignEmojis.smile,
    successText: 'ابتسمت له، وبقيتوا مبسوطين مع بعض.',
  ),
  SignSituation(
    id: 'wait',
    sender: SignEmojis.mama,
    sign: SignEmojis.stopHand,
    lookCaption: 'ماما بتكلم بابا في التليفون.',
    signCaption: 'ماما رفعت إيدها قدام.',
    meaningOptions: [
      SignOption('🏃', 'تعال', girlLabel: 'تعالي'),
      SignOption('😴', 'نوم'),
      SignOption(SignEmojis.waiting, 'استنى شوية', girlLabel: 'استني شوية'),
    ],
    correctMeaning: 2,
    replyOptions: [
      SignOption(SignEmojis.waiting, 'أستنى مكاني'),
      SignOption(
        '📣',
        'أنادي بصوت عالي',
        outcome: 'ماما مش عارفة تسمع التليفون.',
      ),
      SignOption(
        '🏃',
        'أجري عليها',
        outcome: 'ماما لسه بتتكلم، ومش هتعرف ترد دلوقتي.',
      ),
    ],
    correctReply: 0,
    senderReaction: SignEmojis.smile,
    successText: 'استنيت مكانك بهدوء، وماما قالت لك: برافو!',
    // She is still on the phone, not sad.
    wrongReplyPose: SignPose.stopHand,
  ),
  SignSituation(
    id: 'thumbs_up',
    sender: SignEmojis.friend,
    sign: SignEmojis.thumbsUp,
    lookCaption: 'صاحبك شاف رسمتك.',
    signCaption: 'صاحبك رفع صباعه لفوق.',
    meaningOptions: [
      SignOption('👏', 'برافو، حلو'),
      SignOption('😢', 'زعل'),
      SignOption(SignEmojis.stopHand, 'وقّف', girlLabel: 'وقّفي'),
    ],
    correctMeaning: 0,
    replyOptions: [
      SignOption(SignEmojis.thanks, 'أقول شكراً'),
      SignOption('😠', 'أزعل', outcome: 'صاحبك كان بيقول حاجة حلوة، واستغرب.'),
      SignOption('🙈', 'أستخبى', outcome: 'صاحبك بيدوّر عليك، ومش لاقيك.'),
    ],
    correctReply: 0,
    senderReaction: SignEmojis.smile,
    successText: 'قلت شكراً، وصاحبك فرح.',
  ),
];
