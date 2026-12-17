import 'package:flutter/foundation.dart';

import '../data/session_storage.dart';
import '../data/shared_preferences_session_storage.dart';
import '../models/session_evaluation.dart';

/// All the session evaluations, newest session first. The Home card, the
/// follow-up page, and the evaluation form all listen to the same list.
class SessionEvaluations extends ChangeNotifier {
  SessionEvaluations(this._storage);

  static final SessionEvaluations instance = SessionEvaluations(
    SharedPreferencesSessionStorage(),
  );

  final SessionStorage _storage;

  List<SessionEvaluation> _evaluations = [];
  bool _isLoaded = false;

  List<SessionEvaluation> get evaluations => List.unmodifiable(_evaluations);

  /// The latest session, or null if nothing was evaluated yet.
  SessionEvaluation? get lastSession =>
      _evaluations.isEmpty ? null : _evaluations.first;

  /// Reads the saved evaluations once. Keeps an empty list if they cannot be
  /// read, so the app keeps working (requirement 21.1).
  Future<void> load() async {
    if (_isLoaded) return;
    _isLoaded = true;
    try {
      _evaluations = _sorted(await _storage.readAll());
      notifyListeners();
    } on Object {
      // Nothing could be read, so the list stays empty.
    }
  }

  /// Adds [evaluation], or replaces the one with the same id.
  Future<void> save(SessionEvaluation evaluation) async {
    _evaluations = _sorted([
      for (final saved in _evaluations)
        if (saved.id != evaluation.id) saved,
      evaluation,
    ]);
    notifyListeners();
    await _write();
  }

  /// Forgets the list in memory after all the app's data was deleted, so
  /// old evaluations are not shown or saved again.
  void clear() {
    _evaluations = [];
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _evaluations = [
      for (final saved in _evaluations)
        if (saved.id != id) saved,
    ];
    notifyListeners();
    await _write();
  }

  Future<void> _write() async {
    try {
      await _storage.writeAll(_evaluations);
    } on Object {
      // Saving is best effort: the list still works until the app closes.
    }
  }

  // Newest session first; for the same day, the one entered last comes first.
  static List<SessionEvaluation> _sorted(List<SessionEvaluation> list) {
    return [...list]..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }
}
