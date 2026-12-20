import '../../../core/stars/stars_manager.dart';
import '../../communication/data/sign_progress_storage.dart';
import '../../games/data/game_results_storage.dart';
import '../../stories/question_stories/data/story_progress_storage.dart';
import '../logic/monthly_report.dart';

/// Where the monthly report reads the child's records from.
///
/// The report only knows this interface, so the storage can change later
/// without touching it (requirement 21.3).
abstract interface class ReportDataSource {
  Future<ReportData> read();
}

/// Reads the records the sections save on the phone.
class DeviceReportDataSource implements ReportDataSource {
  DeviceReportDataSource({
    SignProgressStorage? signs,
    StoryProgressStorage? stories,
    GameResultsStorage? games,
  }) : _signs = signs ?? SharedPreferencesSignProgressStorage(),
       _stories = stories ?? SharedPreferencesStoryProgressStorage(),
       _games = games ?? const SharedPreferencesGameResultsStorage();

  final SignProgressStorage _signs;
  final StoryProgressStorage _stories;
  final GameResultsStorage _games;

  @override
  Future<ReportData> read() async {
    final stars = await StarsManager.instance.readLog();
    final signs = await _signs.readAnswers();
    final stories = await _stories.readAnswers();
    final games = await _games.readAll();

    return ReportData(
      stars: stars,
      signAnswers: [
        for (final answer in signs)
          (day: answer.day, success: answer.isFirstTry),
      ],
      storyAnswers: [
        for (final answer in stories)
          (day: answer.day, success: answer.isFirstTry),
      ],
      gameResults: [
        for (final result in games) (day: result.day, success: result.won),
      ],
    );
  }
}
