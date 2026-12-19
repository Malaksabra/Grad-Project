import 'package:flutter/foundation.dart';

import '../../../core/stars/stars_manager.dart';
import '../data/sign_progress_storage.dart';
import '../models/sign_progress.dart';

/// The rules for saving the child's way through the signs, with no UI. They
/// are the same rules as in the stories.
///
/// - Signs left in the middle go on from the same question on the same day,
///   and start again from the beginning on a new day (4.2).
/// - Every answered question is saved: correct on the first try, or after
///   trying again (11.1).
/// - Everything is saved as soon as it changes (18.4).
/// - In the parents' preview nothing is saved, and the signs start from the
///   beginning (1.4).
class SignProgressTracker {
  SignProgressTracker({
    SignProgressStorage? storage,
    DateTime Function() now = DateTime.now,
    bool Function()? isParentPreview,
  }) : _storage = storage ?? SharedPreferencesSignProgressStorage(),
       _now = now,
       _isParentPreview =
           isParentPreview ?? (() => StarsManager.instance.isParentPreview);

  final SignProgressStorage _storage;
  final DateTime Function() _now;
  final bool Function() _isParentPreview;

  String get _today {
    final now = _now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// Where the child stopped today, or null to start from the beginning.
  Future<SignProgress?> readToday() async {
    if (_isParentPreview()) return null;
    final progress = await _storage.readProgress();
    if (progress == null || progress.day != _today || progress.isCompleted) {
      return null;
    }
    return progress;
  }

  /// Saves that the child is at [step] of a situation, with the options of
  /// its question that are already faded.
  Future<void> reach(
    String situationId,
    SignStep step, {
    Set<int> wrongOptions = const {},
  }) => _save(
    () => _storage.writeProgress(
      SignProgress(
        day: _today,
        situationId: situationId,
        step: step,
        wrongOptions: wrongOptions,
      ),
    ),
  );

  /// Saves that the last situation was finished. Opening the signs again
  /// starts from the beginning.
  Future<void> completeAll(String lastSituationId) => _save(
    () => _storage.writeProgress(
      SignProgress(
        day: _today,
        situationId: lastSituationId,
        step: SignStep.result,
        isCompleted: true,
      ),
    ),
  );

  /// Saves one answered question.
  Future<void> recordAnswer(
    String situationId,
    SignStep question, {
    required bool isFirstTry,
  }) => _save(
    () => _storage.addAnswer(
      SignAnswerRecord(
        situationId: situationId,
        question: question,
        day: _today,
        isFirstTry: isFirstTry,
      ),
    ),
  );

  // Saving never stops the child: if it fails, the signs go on.
  Future<void> _save(Future<void> Function() write) async {
    if (_isParentPreview()) return;
    try {
      await write();
    } on Object catch (error) {
      debugPrint('Sign progress could not be saved: $error');
    }
  }
}
