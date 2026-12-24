import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../child_profile/character/child_friend.dart';
import '../../child_profile/child_profile_texts.dart';
import '../../child_profile/current_child.dart';
import '../../child_profile/edit_child_profile.dart';

/// The child's picture at the top of the parents' home page. The small pen
/// shows that a tap opens the child's details.
class ChildDetailsButton extends StatelessWidget {
  const ChildDetailsButton({super.key});

  static const double _faceSize = 76;
  static const double _penSize = 28;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: ChildProfileTexts.editTitle,
      child: Tooltip(
        message: ChildProfileTexts.editTitle,
        excludeFromSemantics: true,
        child: InkResponse(
          radius: _faceSize / 2,
          onTap: () =>
              editChildProfile(context, profile: CurrentChild.instance.value),
          child: SizedBox.square(
            dimension: _faceSize,
            child: Stack(
              children: [
                const ChildFriendFace(size: _faceSize),
                PositionedDirectional(
                  bottom: 0,
                  start: 0,
                  child: Container(
                    width: _penSize,
                    height: _penSize,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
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
