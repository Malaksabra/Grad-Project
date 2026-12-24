import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'package:grad_project/features/Home/home_progress.dart';
import 'package:grad_project/features/child_follow_up/logic/home_questionnaires.dart';
import 'package:grad_project/features/child_follow_up/logic/session_evaluations.dart';
import 'package:grad_project/features/child_follow_up/models/home_questionnaire.dart';
import 'package:grad_project/features/child_follow_up/models/session_evaluation.dart';
import 'package:grad_project/features/parent_lock/data/app_data_wiper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'parent_lock_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('deleting all data also clears what is kept in memory', () async {
    final sessions = SessionEvaluations.instance;
    await sessions.save(
      SessionEvaluation(
        id: 'old',
        date: DateTime(2026, 12, 1),
        ratings: const {SessionSkill.socialSkills: SkillRating.improved},
      ),
    );
    await StarsManager.instance.awardStarForUnit(
      type: StarUnitType.signSituation,
      unitId: 'sign_0',
    );
    expect(HomeProgress.instance.completedOf(HomeSection.communication), 1);

    await HomeQuestionnaires.instance.save(
      HomeQuestionnaire(
        id: 'old',
        month: DateTime(2026, 12),
        answeredOn: DateTime(2026, 12),
        answers: const {HomeQuestion.focusTime: 1},
        changes: const {},
      ),
    );

    await DeviceAppDataWiper(InMemoryKeyValueStore()).wipeAll();

    expect(sessions.evaluations, isEmpty);
    expect(HomeQuestionnaires.instance.questionnaires, isEmpty);
    expect(HomeProgress.instance.completedOf(HomeSection.communication), 0);
    // A new evaluation does not bring the old ones back.
    await sessions.save(
      SessionEvaluation(
        id: 'new',
        date: DateTime(2026, 12, 2),
        ratings: const {SessionSkill.socialSkills: SkillRating.same},
      ),
    );
    expect(sessions.evaluations.map((e) => e.id), ['new']);
  });
}
