import '../models/session_evaluation.dart';

/// Where the session evaluations are kept.
///
/// The follow-up code only knows this interface, so the way of saving can
/// change later (for example, to a backend) without touching the screens.
abstract class SessionStorage {
  Future<List<SessionEvaluation>> readAll();

  Future<void> writeAll(List<SessionEvaluation> evaluations);
}

/// Keeps everything in memory only, so it is forgotten when the app closes.
/// Useful in tests, where nothing should be saved on a real phone.
class InMemorySessionStorage implements SessionStorage {
  InMemorySessionStorage([List<SessionEvaluation>? saved])
    : _saved = [...?saved];

  List<SessionEvaluation> _saved;

  @override
  Future<List<SessionEvaluation>> readAll() async => [..._saved];

  @override
  Future<void> writeAll(List<SessionEvaluation> evaluations) async {
    _saved = [...evaluations];
  }
}
