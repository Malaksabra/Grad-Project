import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'package:grad_project/core/stars/stars_manager.dart';
import 'routine_model.dart';
import 'self_reliance_active_screen.dart';
import 'widgets/routine_page.dart';
import 'widgets/routine_parts.dart';

class SelfRelianceCategoriesScreen extends StatefulWidget {
  const SelfRelianceCategoriesScreen({super.key});

  @override
  State<SelfRelianceCategoriesScreen> createState() =>
      _SelfRelianceCategoriesScreenState();
}

class _SelfRelianceCategoriesScreenState
    extends State<SelfRelianceCategoriesScreen> {
  static const double _baseCardHeight = 210;

  String? getBestRoutineImage(String routineId) {
    switch (routineId) {
      case 'bed':
        return 'assets/images/daily_routines/image6.png';
      case 'bathroom':
        return 'assets/images/daily_routines/image9.png';
      case 'clothes':
        return 'assets/images/daily_routines/image14.png';
      case 'breakfast':
        return 'assets/images/daily_routines/image21.png';
      case 'teeth':
        return 'assets/images/daily_routines/image32.png';
      case 'bag':
        return 'assets/images/daily_routines/image38.png';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoutinePage(
      title: 'أعتمد على نفسي',
      onBack: () => Navigator.pop(context),
      guidance: 'يلا نختار حاجة نعملها خطوة بخطوة لوحدنا.',
      onListen: () {},
      children: [
        const RoutineHeading('نعمل إيه؟'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 18,
            // Grows with the text size, so the titles always fit.
            mainAxisExtent: MediaQuery.textScalerOf(
              context,
            ).scale(_baseCardHeight),
          ),
          itemCount: morningRoutinesData.length,
          itemBuilder: (context, index) {
            final routine = morningRoutinesData[index];
            return _SkillCard(
              routine: routine,
              imagePath: getBestRoutineImage(routine.id),
              onTap: () => _open(routine),
            );
          },
        ),
      ],
    );
  }

  Future<void> _open(RoutineData routine) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SelfRelianceActiveScreen(routine: routine),
      ),
    );
    if (completed == true) {
      await StarsManager.instance.awardStarForUnit(
        type: StarUnitType.selfReliance,
        unitId: routine.id,
      );
    }
  }
}

/// One activity: its own picture, its name, and how many steps it has.
class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.routine,
    required this.imagePath,
    required this.onTap,
  });

  final RoutineData routine;
  final String? imagePath;
  final VoidCallback onTap;

  static const double _radius = 28;
  static const double _edgeHeight = 5;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(_radius);
    final fallback = Icon(routine.icon, size: 56, color: AppColors.primary);
    final path = imagePath;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: corners,
        border: Border.all(color: AppColors.cardEdge, width: 1.5),
        boxShadow: const [
          BoxShadow(color: AppColors.cardEdge, offset: Offset(0, _edgeHeight)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: corners,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Expanded(
                  child: path == null
                      ? fallback
                      : Image.asset(
                          path,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => fallback,
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  routine.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${routine.steps.length} خطوات',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
