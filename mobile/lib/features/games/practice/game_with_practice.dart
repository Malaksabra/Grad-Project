import 'package:flutter/material.dart';

import '../data/practice_storage.dart';
import '../models/game_kind.dart';
import '../screens/game_launcher.dart';
import 'practice_help.dart';
import 'practice_page.dart';
import 'shrinks_into_button.dart';

/// A game with "how do we play?" before it, only the first time [player]
/// opens it. After that the game opens at once, and a button in it opens the
/// practice whenever it is needed; all the clocks wait meanwhile.
///
/// A level left in the middle ([savedProgress]) continues right away.
/// Nothing in the practice reaches [onFinished] or [onProgress].
class GameWithPractice extends StatefulWidget {
  const GameWithPractice({
    super.key,
    required this.game,
    required this.levelIndex,
    required this.player,
    this.storage = const SharedPreferencesPracticeStorage(),
    this.onGameStart,
    this.onHelpChanged,
    this.onFinished,
    this.savedProgress,
    this.onProgress,
  });

  final GameKind game;
  final int levelIndex;
  final GamePlayer player;
  final PracticeStorage storage;

  /// Called once, when the real game opens.
  final VoidCallback? onGameStart;

  /// Called with true when the practice is opened from inside the game, and
  /// with false when it closes.
  final ValueChanged<bool>? onHelpChanged;

  final ValueChanged<bool>? onFinished;
  final Map<String, Object?>? savedProgress;
  final ValueChanged<Map<String, Object?>?>? onProgress;

  @override
  State<GameWithPractice> createState() => _GameWithPracticeState();
}

/// [closing] is the short moment when the practice shrinks over the game.
enum _Stage { loading, practice, closing, game }

class _GameWithPracticeState extends State<GameWithPractice>
    with SingleTickerProviderStateMixin {
  final GlobalKey _buttonKey = GlobalKey();
  final ValueNotifier<bool> _isHelpOpen = ValueNotifier(false);
  late final AnimationController _practiceSize = AnimationController(
    vsync: this,
    value: 1,
    duration: ShrinksIntoButton.duration,
  );
  _Stage _stage = _Stage.loading;

  @override
  void initState() {
    super.initState();
    if (widget.savedProgress != null) {
      _stage = _Stage.game;
      widget.onGameStart?.call();
    } else {
      _chooseStage();
    }
  }

  @override
  void dispose() {
    _practiceSize.dispose();
    _isHelpOpen.dispose();
    super.dispose();
  }

  Future<void> _chooseStage() async {
    bool wasSeen;
    try {
      wasSeen = await widget.storage.wasSeen(widget.player, widget.game.name);
    } catch (_) {
      // Showing it once more is better than a game nobody explained.
      wasSeen = false;
    }
    if (!mounted) return;
    if (wasSeen) {
      _openGame();
    } else {
      setState(() => _stage = _Stage.practice);
    }
  }

  void _openGame() {
    setState(() => _stage = _Stage.game);
    widget.onGameStart?.call();
  }

  // The game is already open under the practice while it shrinks.
  void _shrinkPractice() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _stage = _Stage.closing);
    _practiceSize.reverse().whenCompleteOrCancel(() {
      if (mounted) setState(() => _stage = _Stage.game);
    });
  }

  Future<void> _finishPractice() async {
    _openGame();
    _shrinkPractice();
    try {
      await widget.storage.markSeen(widget.player, widget.game.name);
    } catch (_) {
      // Not saved: it only shows by itself once more.
    }
  }

  Future<void> _openHelp() async {
    if (_isHelpOpen.value) return;
    _isHelpOpen.value = true;
    widget.onHelpChanged?.call(true);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ShrinksIntoButton.duration;
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (context, _, _) => PracticePage(
          game: widget.game,
          onPlay: () => Navigator.of(context).pop(),
        ),
        transitionsBuilder: (context, animation, _, child) => ShrinksIntoButton(
          animation: animation,
          buttonKey: _buttonKey,
          child: child,
        ),
      ),
    );
    if (!mounted) return;
    _isHelpOpen.value = false;
    widget.onHelpChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == _Stage.loading) return const Scaffold();
    final isClosing = _stage == _Stage.closing;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_stage != _Stage.practice)
          PracticeHelp(
            key: const ValueKey('game'),
            game: widget.game,
            buttonKey: _buttonKey,
            isOpen: _isHelpOpen,
            open: _openHelp,
            child: buildGameScreen(
              widget.game,
              widget.levelIndex,
              onFinished: widget.onFinished,
              savedProgress: widget.savedProgress,
              onProgress: widget.onProgress,
            ),
          ),
        if (_stage != _Stage.game)
          ExcludeSemantics(
            key: const ValueKey('practice'),
            excluding: isClosing,
            child: IgnorePointer(
              ignoring: isClosing,
              child: ShrinksIntoButton(
                animation: _practiceSize,
                buttonKey: _buttonKey,
                child: PracticePage(game: widget.game, onPlay: _finishPractice),
              ),
            ),
          ),
      ],
    );
  }
}
