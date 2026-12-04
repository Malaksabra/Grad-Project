import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/games_plan.dart';

/// Where the [GamesPlan] is kept.
///
/// The games code only knows this interface, so the way of saving can change
/// later (for example to a server) without touching the screens.
abstract class GamesPlanStorage {
  /// The saved plan, or null if nothing was saved yet.
  Future<GamesPlan?> read();

  Future<void> write(GamesPlan plan);
}

/// Keeps the plan in memory only, so it is forgotten when the app closes.
/// Useful in tests, where nothing should be saved on a real phone.
class InMemoryGamesPlanStorage implements GamesPlanStorage {
  InMemoryGamesPlanStorage([this._plan]);

  GamesPlan? _plan;

  GamesPlan? get saved => _plan;

  @override
  Future<GamesPlan?> read() async => _plan;

  @override
  Future<void> write(GamesPlan plan) async {
    _plan = plan;
  }
}

/// Saves the plan on the phone, so it is still there next time.
class SharedPreferencesGamesPlanStorage implements GamesPlanStorage {
  static const String _key = 'games_plan_v1';

  @override
  Future<GamesPlan?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(_key);
    if (text == null) return null;
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Not a saved games plan');
    }
    return GamesPlan.fromJson(json);
  }

  @override
  Future<void> write(GamesPlan plan) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(plan.toJson()));
  }
}
