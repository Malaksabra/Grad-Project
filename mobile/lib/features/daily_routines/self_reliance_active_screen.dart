import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

import '../../core/feedback/praise_on_open.dart';
import '../../core/theme/app_fonts.dart';
import '../../shared/widgets/parent_card.dart';
import 'routine_model.dart';
import 'widgets/routine_page.dart';
import 'widgets/routine_parts.dart';

class SelfRelianceActiveScreen extends StatefulWidget {
  final RoutineData routine;

  const SelfRelianceActiveScreen({super.key, required this.routine});

  @override
  State<SelfRelianceActiveScreen> createState() =>
      _SelfRelianceActiveScreenState();
}

class _SelfRelianceActiveScreenState extends State<SelfRelianceActiveScreen> {
  int currentStepIndex = 0;

  Future<void> _nextStep() async {
    if (currentStepIndex < widget.routine.steps.length - 1) {
      setState(() {
        currentStepIndex++;
      });
    } else {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => PraiseOnOpen(
          child: RoutineDoneDialog(
            title: 'شاطر يا بطل! 🎉',
            message: 'عملت نشاط ${widget.routine.title} بنفسك!',
            onClose: () => Navigator.pop(context),
          ),
        ),
      );
      // Also when the phone's back button closed the message, so the star of
      // a finished activity is never lost (4.1).
      if (mounted) Navigator.pop(context, true);
    }
  }

  void _previousStep() {
    if (currentStepIndex > 0) {
      setState(() {
        currentStepIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = widget.routine.steps[currentStepIndex];
    final bool isLastStep = currentStepIndex == widget.routine.steps.length - 1;
    final bool isFirstStep = currentStepIndex == 0;

    String encouragementText;
    if (isFirstStep) {
      encouragementText = 'يلا يا بطل! أول حاجة هنعملها: ${currentStep.title}';
    } else if (isLastStep) {
      encouragementText = 'برافو عليك! ودلوقتي آخر خطوة: ${currentStep.title}';
    } else {
      encouragementText = 'برافو! والخطوة اللي بعدها: ${currentStep.title}';
    }

    return RoutinePage(
      title: widget.routine.title,
      onBack: () => Navigator.pop(context),
      guidance: encouragementText,
      onListen: () {},
      children: [
        _ProgressDashes(
          count: widget.routine.steps.length,
          current: currentStepIndex,
        ),
        const SizedBox(height: 16),
        ParentCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              RoutineTag(
                'خطوة ${currentStepIndex + 1} من ${widget.routine.steps.length}',
                background: AppColors.primarySoft,
                foreground: AppColors.primaryDark,
              ),
              const SizedBox(height: 16),
              StepPicture(
                imagePath: currentStep.imagePath,
                icon: currentStep.iconData ?? widget.routine.icon,
                size: 230,
              ),
              const SizedBox(height: 16),
              Text(
                currentStep.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (!isFirstStep) ...[
              Expanded(
                flex: 2,
                child: RoutineButton(
                  label: 'السابقة',
                  isPrimary: false,
                  onPressed: _previousStep,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 3,
              child: RoutineButton(
                label: isLastStep ? 'خلصت كله!' : 'الخطوة التالية',
                icon: isLastStep
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                onPressed: _nextStep,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One dash per step; the steps so far are filled.
class _ProgressDashes extends StatelessWidget {
  const _ProgressDashes({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Container(
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i <= current ? AppColors.secondary : AppColors.track,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }
}
