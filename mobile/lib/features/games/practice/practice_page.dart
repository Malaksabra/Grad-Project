import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/feedback/reaction_overlay.dart';
import '../../../core/theme/app_colors.dart';
import '../../child_profile/character/child_friend.dart';
import '../games_texts.dart';
import '../models/game_kind.dart';
import '../widgets/game_button.dart';
import '../widgets/games_page.dart';
import '../widgets/games_panel.dart';
import 'circuit_practice.dart';
import 'color_code_practice.dart';
import 'memory_practice.dart';
import 'odd_one_out_practice.dart';
import 'practice.dart';
import 'practice_hand.dart';
import 'puzzle_practice.dart';

/// "How do we play?", shown before a game without words: a hand plays a tiny
/// round, then the child plays it himself. [onPlay] opens the real game, and
/// can be tapped at any time.
class PracticePage extends StatefulWidget {
  const PracticePage({super.key, required this.game, required this.onPlay});

  final GameKind game;
  final VoidCallback onPlay;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

enum _Phase { watch, tryIt, done }

class _PracticePageState extends State<PracticePage> {
  static const Duration _handMove = Duration(milliseconds: 650);
  static const Duration _press = Duration(milliseconds: 260);
  static const Duration _breath = Duration(milliseconds: 700);

  late final Practice _practice = switch (widget.game) {
    GameKind.memory => MemoryPractice(),
    GameKind.puzzle => PuzzlePractice(),
    GameKind.oddOneOut => OddOneOutPractice(),
    GameKind.circuit => CircuitPractice(),
    GameKind.colorCode => ColorCodePractice(),
  };

  final ReactionFeedback _feedback = ReactionFeedback();
  final GlobalKey _boardKey = GlobalKey();
  final Map<String, GlobalKey> _spots = {};

  _Phase _phase = _Phase.watch;
  Timer? _timer;
  bool _isPressing = false;

  /// The spot the hand is on, and where that is on the board. Null hides it.
  String? _spot;
  Offset? _handAt;

  @override
  void initState() {
    super.initState();
    _practice.startDemo();
    _practice.addListener(_onPracticeChanged);
    _timer = Timer(_breath, () => _showStep(0));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _practice.dispose();
    _feedback.dispose();
    super.dispose();
  }

  void _onPracticeChanged() {
    setState(() {
      if (_phase != _Phase.tryIt) return;
      _spot = _practice.hint;
      if (_practice.isDone) {
        _phase = _Phase.done;
        _feedback.good();
      }
    });
  }

  void _watch() {
    _timer?.cancel();
    setState(() {
      _phase = _Phase.watch;
      _spot = null;
      _isPressing = false;
    });
    _feedback.clear();
    _practice.startDemo();
    _timer = Timer(_breath, () => _showStep(0));
  }

  // The hand goes to the spot, taps it, and waits so the child sees.
  void _showStep(int index) {
    final steps = _practice.demo;
    if (index == steps.length) return _try();
    final step = steps[index];
    setState(() => _spot = step.spot);
    void next() => _timer = Timer(step.pause, () => _showStep(index + 1));
    _timer = Timer(_handMove, () {
      if (!step.taps) return next();
      setState(() => _isPressing = true);
      _timer = Timer(_press, () {
        setState(() => _isPressing = false);
        _practice.tap(step.spot);
        next();
      });
    });
  }

  void _try() {
    _timer?.cancel();
    _phase = _Phase.tryIt;
    _isPressing = false;
    _practice.startTry();
  }

  // A child who taps before the hand finished takes his turn right away.
  void _onTap(String spot) {
    if (_phase == _Phase.watch) return _try();
    _practice.tap(spot);
  }

  Widget _buildSpot(String id, Widget child) =>
      KeyedSubtree(key: _spots.putIfAbsent(id, GlobalKey.new), child: child);

  // Finds the middle of the spot on the board, after it was laid out.
  void _placeHand(Duration _) {
    if (!mounted) return;
    final spot = _spots[_spot]?.currentContext?.findRenderObject();
    final board = _boardKey.currentContext?.findRenderObject();
    final Offset? place;
    if (_spot == null || spot is! RenderBox || board is! RenderBox) {
      place = null;
    } else {
      place = spot.localToGlobal(
        spot.size.center(Offset.zero),
        ancestor: board,
      );
    }
    if (place != _handAt) setState(() => _handAt = place);
  }

  @override
  Widget build(BuildContext context) {
    return GamesPage(
      title: widget.game.title,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WatchThenTry(isWatching: _phase == _Phase.watch),
            const SizedBox(height: 12),
            Expanded(child: GamesPanel(child: _buildBoard())),
            const SizedBox(height: 14),
            Row(
              children: [
                _AgainButton(onTap: _watch),
                const SizedBox(width: 12),
                Expanded(
                  child: GameButton(
                    GamesTexts.practicePlay,
                    primary: _phase == _Phase.done,
                    big: true,
                    onTap: widget.onPlay,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return LayoutBuilder(
      builder: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback(_placeHand);
        final hand = _handAt;
        return Stack(
          key: _boardKey,
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.all(6),
              child: FittedBox(
                // The board is scaled as one picture, so its few words are
                // not made bigger a second time.
                child: MediaQuery.withNoTextScaling(
                  child: SizedBox.fromSize(
                    size: _practice.boardSize,
                    child: _practice.buildBoard(_buildSpot, _onTap),
                  ),
                ),
              ),
            ),
            ReactionOverlay(feedback: _feedback),
            if (hand != null)
              AnimatedPositioned(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : _handMove,
                curve: Curves.easeInOut,
                left: hand.dx - PracticeHand.tip.dx,
                top: hand.dy - PracticeHand.tip.dy,
                child: IgnorePointer(
                  child: PracticeHand(
                    key: const ValueKey('practice_hand'),
                    isPressing: _isPressing,
                    isInviting: _phase == _Phase.tryIt,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The turtle, an eye and a hand: first we watch, then we try. The one we
/// are at is filled.
class _WatchThenTry extends StatelessWidget {
  const _WatchThenTry({required this.isWatching});

  final bool isWatching;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: isWatching ? GamesTexts.practiceWatch : GamesTexts.practiceTry,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ChildFriendFace(size: 60),
          const SizedBox(width: 14),
          _Sign(icon: Icons.visibility_rounded, isOn: isWatching),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward, color: AppColors.primary),
          ),
          _Sign(icon: Icons.touch_app_rounded, isOn: !isWatching),
        ],
      ),
    );
  }
}

class _Sign extends StatelessWidget {
  const _Sign({required this.icon, required this.isOn});

  final IconData icon;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: isOn ? AppColors.primary : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isOn ? AppColors.primary : AppColors.line,
          width: 2,
        ),
      ),
      child: Icon(
        icon,
        size: 28,
        color: isOn ? Colors.white : AppColors.disabledText,
      ),
    );
  }
}

/// Shows the hand's round again.
class _AgainButton extends StatelessWidget {
  const _AgainButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: GamesTexts.practiceAgain,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: 60,
            child: Icon(
              Icons.replay_rounded,
              size: 30,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
