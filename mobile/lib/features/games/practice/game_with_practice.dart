import 'package:flutter/material.dart';

import '../data/practice_storage.dart';
import '../models/game_kind.dart';
import '../screens/game_launcher.dart';
import 'practice_help.dart';
import 'practice_page.dart';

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

enum _Stage { loading, practice, game }

class _GameWithPracticeState extends State<GameWithPractice> {
  final ValueNotifier<bool> _isHelpOpen = ValueNotifier(false);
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

  Future<void> _finishPractice() async {
    _openGame();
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
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PracticePage(
          game: widget.game,
          onPlay: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (!mounted) return;
    _isHelpOpen.value = false;
    widget.onHelpChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _Stage.loading => const Scaffold(),
      _Stage.practice => PracticePage(
        game: widget.game,
        onPlay: _finishPractice,
      ),
      _Stage.game => PracticeHelp(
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
    };
  }
}
