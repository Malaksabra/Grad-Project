import '../models/home_questionnaire.dart';

/// Where the parents' monthly answers are kept. The screens only know this
/// interface, so the way of saving can change later without touching them.
abstract class QuestionnaireStorage {
  Future<List<HomeQuestionnaire>> readAll();

  Future<void> writeAll(List<HomeQuestionnaire> questionnaires);
}

/// Keeps everything in memory only, so it is forgotten when the app closes.
/// Useful in tests, where nothing should be saved on a real phone.
class InMemoryQuestionnaireStorage implements QuestionnaireStorage {
  InMemoryQuestionnaireStorage([List<HomeQuestionnaire>? saved])
    : _saved = [...?saved];

  List<HomeQuestionnaire> _saved;

  @override
  Future<List<HomeQuestionnaire>> readAll() async => [..._saved];

  @override
  Future<void> writeAll(List<HomeQuestionnaire> questionnaires) async {
    _saved = [...questionnaires];
  }
}
