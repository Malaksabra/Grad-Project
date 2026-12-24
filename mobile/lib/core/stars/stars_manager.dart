import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StarUnitType { routine, selfReliance, signSituation, story, game }

/// One star the child earned: the day and the kind of unit. The monthly
/// report counts them per month and per section (requirements 11.1, 11.2).
class StarRecord {
  const StarRecord({required this.day, required this.type});

  factory StarRecord.fromJson(Map<String, dynamic> json) => StarRecord(
    day: json['day'] as String,
    type: StarUnitType.values.byName(json['type'] as String),
  );

  /// The day as text, like "2026-12-17".
  final String day;
  final StarUnitType type;

  Map<String, dynamic> toJson() => {'day': day, 'type': type.name};
}

class StarsManager extends ChangeNotifier {
  StarsManager._();

  static final StarsManager instance = StarsManager._();

  static const String _totalStarsKey = 'stars_total_v1';
  static const String _claimedDateKey = 'stars_claimed_date_v1';
  static const String _claimedUnitsKey = 'stars_claimed_units_v1';
  static const String _logKey = 'stars_log_v1';

  int _totalStars = 0;
  String _trackedDate = _todayKey();
  Set<String> _claimedToday = <String>{};
  int _parentPreviewDepth = 0;

  int get totalStars => _totalStars;
  bool get isParentPreview => _parentPreviewDepth > 0;

  void enterParentPreview() {
    if (_parentPreviewDepth == 0) {
      _parentPreviewDepth = 1;
      notifyListeners();
    } else {
      _parentPreviewDepth++;
    }
  }

  void exitParentPreview() {
    if (_parentPreviewDepth > 0) {
      _parentPreviewDepth--;
      if (_parentPreviewDepth == 0) {
        notifyListeners();
      }
    }
  }

  void setParentPreviewMode(bool enabled) {
    if (enabled) {
      if (_parentPreviewDepth == 0) {
        _parentPreviewDepth = 1;
        notifyListeners();
      }
    } else {
      if (_parentPreviewDepth != 0) {
        _parentPreviewDepth = 0;
        notifyListeners();
      }
    }
  }

  T runWithoutStars<T>(T Function() action) {
    enterParentPreview();
    try {
      return action();
    } finally {
      exitParentPreview();
    }
  }

  Future<T> runWithoutStarsAsync<T>(Future<T> Function() action) async {
    enterParentPreview();
    try {
      return await action();
    } finally {
      exitParentPreview();
    }
  }

  static String _todayKey([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// استدعيها مرة واحدة عند بداية التطبيق في main() قبل runApp
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _totalStars = prefs.getInt(_totalStarsKey) ?? 0;

    final savedDate = prefs.getString(_claimedDateKey);
    final today = _todayKey();

    if (savedDate == today) {
      _trackedDate = today;
      final rawList = prefs.getStringList(_claimedUnitsKey) ?? const <String>[];
      _claimedToday = rawList.toSet();
    } else {
      _trackedDate = today;
      _claimedToday = <String>{};
      await prefs.setString(_claimedDateKey, _trackedDate);
      await prefs.setStringList(_claimedUnitsKey, const <String>[]);
    }

    notifyListeners();
  }

  Future<void> _ensureCurrentDay(SharedPreferences prefs) async {
    final today = _todayKey();
    if (_trackedDate != today) {
      _trackedDate = today;
      _claimedToday = <String>{};
      await prefs.setString(_claimedDateKey, _trackedDate);
      await prefs.setStringList(_claimedUnitsKey, const <String>[]);
    }
  }

  String _unitKey(StarUnitType type, String unitId) => '${type.name}:$unitId';

  bool hasClaimedToday(StarUnitType type, String unitId) {
    if (_trackedDate != _todayKey()) return false;
    return _claimedToday.contains(_unitKey(type, unitId.trim()));
  }

  /// How many units the child finished today: of one [type], or of all of
  /// them. It starts from zero on a new day.
  int doneToday([StarUnitType? type]) {
    if (_trackedDate != _todayKey()) return 0;
    if (type == null) return _claimedToday.length;
    return _claimedToday.where((key) => key.startsWith('${type.name}:')).length;
  }

  /// تمنح نجمة واحدة فقط إذا لم تُحتسب هذه الوحدة اليوم ولم يكن المستخدم في وضع معاينة الأهل.
  /// ترجع true لو تم إضافة نجمة جديدة، و false لو كانت مأخوذة اليوم أو غير مسموحة.
  Future<bool> awardStarForUnit({
    required StarUnitType type,
    required String unitId,
    bool isParentPreview = false,
    bool isComingSoon = false,
  }) async {
    if (this.isParentPreview || isParentPreview || isComingSoon) return false;
    final cleanId = unitId.trim();
    if (cleanId.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    await _ensureCurrentDay(prefs);

    final key = _unitKey(type, cleanId);
    if (_claimedToday.contains(key)) {
      return false;
    }

    _claimedToday.add(key);
    _totalStars += 1;

    await prefs.setInt(_totalStarsKey, _totalStars);
    await prefs.setString(_claimedDateKey, _trackedDate);
    await prefs.setStringList(_claimedUnitsKey, _claimedToday.toList());
    await prefs.setStringList(_logKey, [
      ...?prefs.getStringList(_logKey),
      jsonEncode(StarRecord(day: _trackedDate, type: type).toJson()),
    ]);

    notifyListeners();
    return true;
  }

  /// Every star earned since the log started, oldest first. Gives an empty
  /// list if it cannot be read, so the report still opens (requirement 18.1).
  Future<List<StarRecord>> readLog() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return [
        for (final raw in prefs.getStringList(_logKey) ?? const <String>[])
          StarRecord.fromJson(jsonDecode(raw) as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Stars log could not be read: $error');
      return [];
    }
  }
}
