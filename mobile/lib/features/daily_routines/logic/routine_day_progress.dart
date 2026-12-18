import '../../games/logic/day_key.dart';

/// Where the child is in one routine today.
class RoutineRun {
  RoutineRun({this.currentStep = 0, Set<int>? doneSteps})
      : doneSteps = doneSteps ?? <int>{};

  /// The step to resume from (requirement 4.2).
  int currentStep;

  /// The steps finished in the current session (requirement 8.5).
  final Set<int> doneSteps;

  bool get hasStarted => currentStep > 0 || doneSteps.isNotEmpty;

  Map<String, dynamic> toJson() => {
        'currentStep': currentStep,
        'doneSteps': doneSteps.toList()..sort(),
      };

  factory RoutineRun.fromJson(Map<String, dynamic> json) => RoutineRun(
        currentStep: (json['currentStep'] as num?)?.toInt() ?? 0,
        doneSteps: {
          for (final step in (json['doneSteps'] as List? ?? const []))
            (step as num).toInt(),
        },
      );
}

/// The morning schedule of one day: which routines are done and where the
/// child stopped inside the others. On a new day everything starts again
/// from the beginning (requirement 4.2).
class RoutineDayProgress {
  RoutineDayProgress({
    required this.day,
    Set<String>? completedRoutines,
    Map<String, RoutineRun>? runs,
  })  : completedRoutines = completedRoutines ?? <String>{},
        runs = runs ?? <String, RoutineRun>{};

  factory RoutineDayProgress.today([DateTime? now]) =>
      RoutineDayProgress(day: dayKey(now ?? DateTime.now()));

  final String day;
  final Set<String> completedRoutines;
  final Map<String, RoutineRun> runs;

  bool isToday([DateTime? now]) => day == dayKey(now ?? DateTime.now());

  bool isCompleted(String routineId) => completedRoutines.contains(routineId);

  RoutineRun runOf(String routineId) =>
      runs.putIfAbsent(routineId, RoutineRun.new);

  /// The child finished [step] of [routineId] and moves to [nextStep].
  void finishStep(String routineId, int step, int nextStep) {
    final run = runOf(routineId);
    run.doneSteps.add(step);
    run.currentStep = nextStep;
  }

  /// The child moved to [step] without finishing the one before (for
  /// example after no answer to "more time").
  void moveTo(String routineId, int step) => runOf(routineId).currentStep = step;

  void completeRoutine(String routineId) {
    completedRoutines.add(routineId);
    runs.remove(routineId);
  }

  /// "Start over": the routine begins again from its first step.
  void restart(String routineId) => runs.remove(routineId);

  Map<String, dynamic> toJson() => {
        'day': day,
        'completedRoutines': completedRoutines.toList(),
        'runs': {for (final e in runs.entries) e.key: e.value.toJson()},
      };

  factory RoutineDayProgress.fromJson(Map<String, dynamic> json) =>
      RoutineDayProgress(
        day: json['day'] as String,
        completedRoutines: {
          for (final id in (json['completedRoutines'] as List? ?? const []))
            id as String,
        },
        runs: {
          for (final e in (json['runs'] as Map? ?? const {}).entries)
            e.key as String:
                RoutineRun.fromJson(Map<String, dynamic>.from(e.value as Map)),
        },
      );
}
