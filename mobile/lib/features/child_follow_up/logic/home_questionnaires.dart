import 'package:flutter/foundation.dart';

import '../data/questionnaire_storage.dart';
import '../data/shared_preferences_questionnaire_storage.dart';
import '../models/home_questionnaire.dart';
import 'questionnaire_schedule.dart';

/// All the parents' questionnaires, newest first. The follow-up page and the
/// monthly report read the same list.
class HomeQuestionnaires extends ChangeNotifier {
  HomeQuestionnaires(this._storage);

  static final HomeQuestionnaires instance = HomeQuestionnaires(
    SharedPreferencesQuestionnaireStorage(),
  );

  final QuestionnaireStorage _storage;

  List<HomeQuestionnaire> _questionnaires = [];
  bool _isLoaded = false;
  bool _hasRead = false;

  List<HomeQuestionnaire> get questionnaires =>
      List.unmodifiable(_questionnaires);

  /// The parents never answered. False while the saved answers are read, so
  /// the reminder does not flash when the app opens.
  bool get needsStartingPoint => _hasRead && _questionnaires.isEmpty;

  /// Reads the saved answers once. Keeps an empty list if they cannot be
  /// read, so the app keeps working.
  Future<void> load() async {
    if (_isLoaded) return;
    _isLoaded = true;
    try {
      _questionnaires = _sorted(await _storage.readAll());
    } on Object {
      // Nothing could be read, so the list stays empty.
    }
    _hasRead = true;
    notifyListeners();
  }

  /// The month the parents can answer about on [today], or null.
  DateTime? monthToAnswer(DateTime today) {
    return QuestionnaireSchedule.monthToAnswer(
      today,
      _questionnaires.firstOrNull?.answeredOn,
    );
  }

  /// The one answered before [questionnaire], to compare with, or null if it
  /// is the starting point.
  HomeQuestionnaire? before(HomeQuestionnaire questionnaire) {
    final index = _questionnaires.indexWhere(
      (saved) => saved.id == questionnaire.id,
    );
    if (index < 0) return null;
    return _questionnaires.elementAtOrNull(index + 1);
  }

  /// Whether [questionnaire] is the first one, or would be when it is null
  /// because it is still new.
  bool isStartingPoint(HomeQuestionnaire? questionnaire) =>
      questionnaire == null
      ? _questionnaires.isEmpty
      : before(questionnaire) == null;

  /// Adds [questionnaire], or replaces the one with the same id.
  Future<void> save(HomeQuestionnaire questionnaire) async {
    _questionnaires = _sorted([
      for (final saved in _questionnaires)
        if (saved.id != questionnaire.id) saved,
      questionnaire,
    ]);
    notifyListeners();
    try {
      await _storage.writeAll(_questionnaires);
    } on Object {
      // Saving is best effort: the list still works until the app closes.
    }
  }

  /// Forgets the list in memory after all the app's data was deleted.
  void clear() {
    _questionnaires = [];
    notifyListeners();
  }

  static List<HomeQuestionnaire> _sorted(List<HomeQuestionnaire> list) {
    return [...list]..sort((a, b) {
      final byDate = b.answeredOn.compareTo(a.answeredOn);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }
}
