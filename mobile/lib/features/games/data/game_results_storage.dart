import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/stars/stars_manager.dart';

/// One finished game level: won, or lost when its time ran out
/// (requirement 11.1).
class GameResultRecord {
  const GameResultRecord({
    required this.day,
    required this.game,
    required this.level,
    required this.won,
  });

  factory GameResultRecord.fromJson(Map<String, dynamic> json) {
    return GameResultRecord(
      day: json['day'] as String,
      game: json['game'] as String,
      level: json['level'] as int,
      won: json['won'] as bool,
    );
  }

  /// The day as text, like "2026-12-17".
  final String day;

  /// The name of the game kind, like "memory".
  final String game;
  final int level;
  final bool won;

  Map<String, dynamic> toJson() => {
    'day': day,
    'game': game,
    'level': level,
    'won': won,
  };
}

/// Where the games keep the child's results.
///
/// The screens only know this interface, so the storage can change later
/// without touching them (requirement 21.3).
abstract interface class GameResultsStorage {
  Future<List<GameResultRecord>> readAll();
  Future<void> add(GameResultRecord record);
}

/// Saves on the phone with SharedPreferences. Deleting all the app's data
/// clears it too. Nothing is saved while the parent previews (1.4).
class SharedPreferencesGameResultsStorage implements GameResultsStorage {
  const SharedPreferencesGameResultsStorage();

  static const String _key = 'game_results_v1';

  @override
  Future<List<GameResultRecord>> readAll() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return [
        for (final raw in preferences.getStringList(_key) ?? const [])
          GameResultRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Game results could not be read: $error');
      return [];
    }
  }

  @override
  Future<void> add(GameResultRecord record) async {
    if (StarsManager.instance.isParentPreview) return;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(_key, [
        ...?preferences.getStringList(_key),
        jsonEncode(record.toJson()),
      ]);
    } on Object catch (error) {
      debugPrint('Game result could not be saved: $error');
    }
  }
}
