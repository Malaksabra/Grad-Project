import 'package:shared_preferences/shared_preferences.dart';

/// Who plays. The parents may try a game before the child does, and the
/// child must still be shown how to play it.
enum GamePlayer { child, parent }

/// Remembers which games already showed "how do we play?" by themselves.
abstract class PracticeStorage {
  Future<bool> wasSeen(GamePlayer player, String game);

  Future<void> markSeen(GamePlayer player, String game);
}

/// Saves it on the phone.
class SharedPreferencesPracticeStorage implements PracticeStorage {
  const SharedPreferencesPracticeStorage();

  static String _key(GamePlayer player, String game) =>
      'game_practice_seen_v1_${player.name}_$game';

  @override
  Future<bool> wasSeen(GamePlayer player, String game) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_key(player, game)) ?? false;
  }

  @override
  Future<void> markSeen(GamePlayer player, String game) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_key(player, game), true);
  }
}
