import 'dart:async';

import 'package:flutter/material.dart';
import 'package:grad_project/core/stars/stars_manager.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../communication_colors.dart';
import '../communication_texts.dart';
import '../logic/sign_progress_tracker.dart';
import '../models/sign_progress.dart';
import '../services/recorded_speech_service.dart';
import '../services/speech_service.dart';
import '../signs_data.dart';
import '../widgets/action_buttons.dart';
import '../widgets/sign_character.dart';
import '../widgets/teddy_guide.dart';

// The signs page uses the blue of the communication section.
const CommunicationHue _hue = CommunicationHue.blue;
const double _gap = 16;
const double _panelRadius = 26;
const double _borderWidth = 2;

/// Understand a sign and answer it, in one flow: watch the clip, say what
/// the sign means, pick the sign to answer with, then see what happens.
/// The child's place and answers are saved by [SignProgressTracker].
class SignsScreen extends StatefulWidget {
  const SignsScreen({super.key, this.speechService, this.tracker});

  // Null means our recordings and storage; tests pass fakes.
  final SpeechService? speechService;
  final SignProgressTracker? tracker;

  @override
  State<SignsScreen> createState() => _SignsScreenState();
}

class _SignsScreenState extends State<SignsScreen> {
  static const double _stageRadius = 30;
  static const double _stageBorderAlpha = 0.45;

  // Made here only when none is given, so only then is it freed here.
  late final RecordedSpeechService? _ownSpeech = widget.speechService == null
      ? RecordedSpeechService()
      : null;
  late final SpeechService _speech = widget.speechService ?? _ownSpeech!;
  late final SignProgressTracker _tracker =
      widget.tracker ?? SignProgressTracker();

  // The same balloons and "try again" bubble as everywhere in the app.
  final ReactionFeedback _reaction = ReactionFeedback();

  // False while the saved place is being read.
  bool _isReady = false;

  int _index = 0;
  SignStep _step = SignStep.watch;
  bool _isFinished = false;

  // The current question: its faded options, and whether it was answered.
  Set<int> _wrongOptions = {};
  bool _isRight = false;

  // The reply that did not fit, while its outcome is shown.
  SignOption? _wrongReply;

  SignSituation get _situation => signSituations[_index];
  bool get _isLastSituation => _index == signSituations.length - 1;

  @override
  void initState() {
    super.initState();
    _resume();
  }

  @override
  void dispose() {
    _ownSpeech?.dispose();
    _reaction.dispose();
    super.dispose();
  }

  /// Goes back to where the child stopped today, if they did.
  Future<void> _resume() async {
    final saved = await _tracker.readToday();
    if (!mounted) return;
    final savedIndex = saved == null
        ? -1
        : signSituations.indexWhere((item) => item.id == saved.situationId);
    setState(() {
      _isReady = true;
      if (saved == null || savedIndex < 0) return;
      _index = savedIndex;
      _step = saved.step;
      _wrongOptions = {...saved.wrongOptions};
    });
    if (_step == SignStep.result) _awardStar();
  }

  void _awardStar() {
    StarsManager.instance.awardStarForUnit(
      type: StarUnitType.signSituation,
      unitId: 'sign_$_index',
    );
  }

  void _goTo(SignStep step) {
    _reaction.clear();
    setState(() {
      _step = step;
      _wrongOptions = {};
      _isRight = false;
    });
    _tracker.reach(_situation.id, step);
    if (step == SignStep.result) _awardStar();
  }

  void _onClipFinished() {
    // Replaying the clip later must not send the child back a step.
    if (_step == SignStep.watch) _goTo(SignStep.meaning);
  }

  /// The answering rule (4.3): a wrong option fades and the child tries
  /// again. A wrong reply shows what it leads to first (7.3).
  void _pick(int option, {required int correct, required SignStep next}) {
    if (_isRight || _wrongOptions.contains(option)) return;

    if (option == correct) {
      _tracker.recordAnswer(
        _situation.id,
        _step,
        isFirstTry: _wrongOptions.isEmpty,
      );
      // Saved now, so leaving before "next" does not ask the same question
      // again.
      _tracker.reach(_situation.id, next);
      setState(() => _isRight = true);
      _reaction.good();
      return;
    }

    setState(() {
      _wrongOptions = {..._wrongOptions, option};
      if (_step == SignStep.reply) {
        _wrongReply = _situation.replyOptions[option];
      }
    });
    // After a wrong reply its outcome shows first, with nothing over it. The
    // bubble comes when the child goes back to the question (7.3).
    if (_wrongReply == null) _reaction.tryAgain();
    _tracker.reach(_situation.id, _step, wrongOptions: _wrongOptions);
  }

  void _backToReplyQuestion() {
    setState(() => _wrongReply = null);
    _reaction.tryAgain();
  }

  void _nextSituation() {
    if (_isLastSituation) {
      _tracker.completeAll(_situation.id);
      setState(() => _isFinished = true);
      _reaction.good();
      return;
    }
    _index++;
    _goTo(SignStep.watch);
  }

  void _restart() {
    _index = 0;
    _isFinished = false;
    _goTo(SignStep.watch);
  }

  String get _teddyMessage {
    if (_isFinished) return CommunicationTexts.teddyFinished;
    if (_wrongReply != null) return CommunicationTexts.teddyResult.current;
    return switch (_step) {
      SignStep.watch => CommunicationTexts.teddyWatch.current,
      SignStep.meaning => CommunicationTexts.teddyMeaning,
      SignStep.reply => CommunicationTexts.teddyReply.current,
      SignStep.result => CommunicationTexts.teddyResult.current,
    };
  }

  @override
  Widget build(BuildContext context) {
    final message = _teddyMessage;
    if (!_isReady) return const Scaffold(backgroundColor: Colors.white);

    return Scaffold(
      appBar: AppBar(
        title: const Text(CommunicationTexts.signs),
        backgroundColor: _hue.background,
        foregroundColor: _hue.text,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TeddyGuide(
                  message: message,
                  hue: _hue,
                  onListen: () => _speech.speak(message),
                ),
                const SizedBox(height: _gap),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: CommunicationColors.stage,
                    borderRadius: BorderRadius.circular(_stageRadius),
                    border: Border.all(
                      color: _hue.edge.withValues(alpha: _stageBorderAlpha),
                      width: _borderWidth,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_gap),
                    child: _isFinished ? _buildFinished() : _buildSituation(),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(child: ReactionOverlay(feedback: _reaction)),
        ],
      ),
    );
  }

  Widget _buildSituation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          CommunicationTexts.situationOf(
            number: _index + 1,
            total: signSituations.length,
          ),
          style: TextStyle(color: _hue.text),
        ),
        const SizedBox(height: 8),
        _StepChips(current: _step.index),
        const SizedBox(height: _gap),
        // The key restarts the clip for every new situation.
        _Clip(
          key: ValueKey(_index),
          situation: _situation,
          onFinished: _onClipFinished,
        ),
        const SizedBox(height: _gap),
        _buildStepBody(),
      ],
    );
  }

  Widget _buildStepBody() {
    final situation = _situation;
    final wrongReply = _wrongReply;
    if (wrongReply != null) {
      return _WrongReplyOutcome(
        situation: situation,
        text: wrongReply.currentOutcome ?? CommunicationTexts.tryAgain.current,
        onListen: _speech.speak,
        onTryAgain: _backToReplyQuestion,
      );
    }

    return switch (_step) {
      SignStep.watch => const SizedBox.shrink(),
      SignStep.meaning => _ChoiceGrid(
        header: _SignHeader(situation: situation),
        question: CommunicationTexts.meaningQuestion(situation.sign),
        options: situation.meaningOptions,
        correctIndex: situation.correctMeaning,
        wrongOptions: _wrongOptions,
        isRight: _isRight,
        onPick: (option) => _pick(
          option,
          correct: situation.correctMeaning,
          next: SignStep.reply,
        ),
        nextLabel: CommunicationTexts.goReply,
        onNext: () => _goTo(SignStep.reply),
      ),
      SignStep.reply => _ChoiceGrid(
        header: _SignHeader(
          situation: situation,
          meaning: situation.meaning.currentLabel,
        ),
        question: CommunicationTexts.replyQuestion.current,
        options: situation.replyOptions,
        correctIndex: situation.correctReply,
        wrongOptions: _wrongOptions,
        isRight: _isRight,
        onPick: (option) => _pick(
          option,
          correct: situation.correctReply,
          next: SignStep.result,
        ),
        nextLabel: CommunicationTexts.seeResult,
        onNext: () => _goTo(SignStep.result),
      ),
      SignStep.result => _buildResult(situation),
    };
  }

  Widget _buildResult(SignSituation situation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          caption: situation.successText,
          child: _Stage(
            sender: situation.sender,
            senderPose: poseOf(situation.senderReaction),
            myPose: poseOf(situation.reply.emoji),
          ),
        ),
        const SizedBox(height: _gap),
        PrimaryActionButton(
          label: _isLastSituation
              ? CommunicationTexts.finish
              : CommunicationTexts.nextSituation,
          onPressed: _nextSituation,
          hue: _hue,
        ),
      ],
    );
  }

  Widget _buildFinished() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          CommunicationTexts.allDone,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: _hue.text),
        ),
        const SizedBox(height: _gap),
        PrimaryActionButton(
          label: CommunicationTexts.again,
          onPressed: _restart,
          hue: _hue,
        ),
      ],
    );
  }
}

/// What a reply that does not fit leads to, shown gently before the child
/// tries again (requirement 7.3).
class _WrongReplyOutcome extends StatelessWidget {
  const _WrongReplyOutcome({
    required this.situation,
    required this.text,
    required this.onListen,
    required this.onTryAgain,
  });

  final SignSituation situation;
  final String text;
  final ValueChanged<String> onListen;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          caption: text,
          child: _Stage(
            sender: situation.sender,
            senderPose: situation.wrongReplyPose,
            myPose: SignPose.idle,
          ),
        ),
        const SizedBox(height: _gap),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: PrimaryActionButton(
                label: CommunicationTexts.tryAgainTogether,
                onPressed: onTryAgain,
                hue: _hue,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: SoundButton(onPressed: () => onListen(text))),
          ],
        ),
      ],
    );
  }
}

/// The three small steps above the clip: watch, understand, reply.
class _StepChips extends StatelessWidget {
  const _StepChips({required this.current});

  // 0 = watch, 1 = understand, 2 = reply, 3 = all done.
  final int current;

  static const List<String> _labels = [
    CommunicationTexts.stepWatch,
    CommunicationTexts.stepUnderstand,
    CommunicationTexts.stepReply,
  ];
  static const Color _idleEdge = Color(0xFFE2EDF8);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _chip(context, i)),
        ],
      ],
    );
  }

  Widget _chip(BuildContext context, int i) {
    final isDone = i < current;
    final isCurrent = i == current;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDone
            ? _hue.text
            : (isCurrent ? _hue.background : Colors.white),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDone ? _hue.text : (isCurrent ? _hue.edge : _idleEdge),
          width: _borderWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        child: Text(
          '${i + 1} ${_labels[i]}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isDone ? Colors.white : _hue.text,
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// A white rounded box with a blue edge and an optional caption.
class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.caption});

  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_panelRadius);

    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: radius,
          border: Border.all(color: _hue.edge, width: _borderWidth),
        ),
        child: Column(
          children: [
            child,
            if (caption != null)
              Padding(
                padding: const EdgeInsets.all(_gap),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    caption!,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: _hue.text),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Two drawn characters side by side. Each one makes its pose with its own
/// body. The sender is on the right (first in Arabic), the child on the left.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.sender,
    required this.senderPose,
    required this.myPose,
  });

  final String sender;
  final SignPose senderPose;
  final SignPose myPose;

  static const double _minHeight = 210;
  static const double _characterHeight = 170;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _minHeight),
      color: _hue.background,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, _gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Scaled down on narrow screens so both characters always fit.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SignCharacter(
                kind: kindOfSender(sender),
                pose: senderPose,
                height: _characterHeight,
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SignCharacter(
                kind: CharacterKind.me,
                pose: myPose,
                height: _characterHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The short clip: look, sign, think. It starts by itself, can be paused
/// and replayed, and tells the page when it reaches the end.
class _Clip extends StatefulWidget {
  const _Clip({super.key, required this.situation, required this.onFinished});

  final SignSituation situation;
  final VoidCallback onFinished;

  @override
  State<_Clip> createState() => _ClipState();
}

class _ClipState extends State<_Clip> {
  static const Duration _frameDuration = Duration(milliseconds: 2900);
  static const Duration _startDelay = Duration(milliseconds: 500);
  static const int _signFrame = 1;
  static const int _thinkFrame = 2;
  static const int _lastFrame = _thinkFrame;

  Timer? _timer;
  int _frame = 0;
  bool _isPlaying = false;

  bool get _isFinished => _frame == _lastFrame && !_isPlaying;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_startDelay, _play);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _play() {
    if (!mounted) return;
    setState(() {
      if (_frame == _lastFrame) _frame = 0;
      _isPlaying = true;
    });
    _schedule();
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _isPlaying = false);
  }

  void _schedule() {
    _timer = Timer(_frameDuration, () {
      if (!mounted) return;
      if (_frame == _lastFrame) {
        setState(() => _isPlaying = false);
        widget.onFinished();
      } else {
        setState(() => _frame++);
        _schedule();
      }
    });
  }

  String get _caption => switch (_frame) {
    _signFrame => widget.situation.signCaption,
    _thinkFrame => CommunicationTexts.watchHint.current,
    _ => widget.situation.lookCaption,
  };

  @override
  Widget build(BuildContext context) {
    final situation = widget.situation;
    final (icon, tooltip) = _isPlaying
        ? (Icons.pause_rounded, CommunicationTexts.pause)
        : _isFinished
        ? (Icons.replay_rounded, CommunicationTexts.replay)
        : (Icons.play_arrow_rounded, CommunicationTexts.play.current);

    return _Panel(
      caption: _caption,
      child: Column(
        children: [
          _Stage(
            sender: situation.sender,
            senderPose: _frame == _signFrame
                ? poseOf(situation.sign)
                : SignPose.idle,
            myPose: _frame == _thinkFrame ? SignPose.thinking : SignPose.idle,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(_gap, 0, _gap, _gap),
            child: Row(
              children: [
                IconButton.filled(
                  tooltip: tooltip,
                  style: IconButton.styleFrom(backgroundColor: _hue.text),
                  onPressed: _isPlaying ? _pause : _play,
                  icon: Icon(icon),
                ),
                const SizedBox(width: 12),
                for (var i = 0; i <= _lastFrame; i++)
                  Expanded(
                    child: Container(
                      height: 10,
                      margin: EdgeInsets.only(left: i < _lastFrame ? 6 : 0),
                      decoration: BoxDecoration(
                        color: i <= _frame
                            ? _hue.edge
                            : CommunicationColors.stage,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The sender and the sign, shown above a question as a reminder.
class _SignHeader extends StatelessWidget {
  const _SignHeader({required this.situation, this.meaning});

  final SignSituation situation;

  // Shown next to the pictures once the child knows what the sign means.
  final String? meaning;

  static const double _characterHeight = 110;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SignCharacter(
              kind: kindOfSender(situation.sender),
              pose: poseOf(situation.sign),
              height: _characterHeight,
            ),
            if (meaning != null) ...[
              const SizedBox(width: 14),
              Flexible(
                child: Text(
                  CommunicationTexts.meaningIs(meaning!),
                  style: TextStyle(color: _hue.text),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A question with picture cards. A wrong card fades and the child tries
/// again; the right card is marked and a button appears to go on.
class _ChoiceGrid extends StatelessWidget {
  const _ChoiceGrid({
    required this.header,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.wrongOptions,
    required this.isRight,
    required this.onPick,
    required this.nextLabel,
    required this.onNext,
  });

  final Widget header;
  final String question;
  final List<SignOption> options;
  final int correctIndex;

  // The faded options.
  final Set<int> wrongOptions;
  final bool isRight;
  final ValueChanged<int> onPick;
  final String nextLabel;
  final VoidCallback onNext;

  static const double _baseCardHeight = 112;
  static const int _columnCount = 3;

  @override
  Widget build(BuildContext context) {
    final cardHeight = MediaQuery.textScalerOf(context).scale(_baseCardHeight);
    final note = isRight
        ? CommunicationTexts.correct
        : (wrongOptions.isEmpty ? '' : CommunicationTexts.tryAgain.current);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 12),
        Text(
          question,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(color: _hue.text),
        ),
        const SizedBox(height: 12),
        GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _columnCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: cardHeight,
          ),
          children: [
            for (var i = 0; i < options.length; i++)
              _SignCard(
                option: options[i],
                isRight: isRight && i == correctIndex,
                isWrong: wrongOptions.contains(i),
                onTap: wrongOptions.contains(i) ? null : () => onPick(i),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // Announced to screen readers when it changes.
        Semantics(
          liveRegion: true,
          child: Text(note, style: TextStyle(color: _hue.text)),
        ),
        if (isRight) ...[
          const SizedBox(height: 8),
          PrimaryActionButton(label: nextLabel, onPressed: onNext, hue: _hue),
        ],
      ],
    );
  }
}

/// One tappable picture card with a solid bottom edge.
class _SignCard extends StatelessWidget {
  const _SignCard({
    required this.option,
    required this.isRight,
    required this.isWrong,
    required this.onTap,
  });

  final SignOption option;
  final bool isRight;
  final bool isWrong;

  // Null once the card is faded.
  final VoidCallback? onTap;

  static const double _radius = 24;
  static const double _edgeHeight = 5;
  static const double _wrongOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(_radius);

    return Opacity(
      opacity: isWrong ? _wrongOpacity : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isRight ? _hue.background : Colors.white,
          borderRadius: borderRadius,
          border: Border.all(
            color: isRight ? _hue.text : _hue.edge,
            width: _borderWidth,
          ),
          // A shadow without blur gives the card its solid bottom edge.
          boxShadow: [
            BoxShadow(color: _hue.edge, offset: const Offset(0, _edgeHeight)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(option.emoji, style: const TextStyle(fontSize: 40)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    option.currentLabel,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(color: _hue.text),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
