import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../features/child_profile/character/child_friend.dart';

/// The child's friend with a speech bubble that tells the child what to do, and a
/// button that reads it aloud.
class GuideBubble extends StatelessWidget {
  const GuideBubble({
    super.key,
    required this.text,
    this.onListen,
    this.listenTooltip,
  });

  final String text;

  /// Leave empty for a bubble without a sound button.
  final VoidCallback? onListen;
  final String? listenTooltip;

  static const double _faceSize = 72;
  static const double _radius = 22;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ChildFriendFace(size: _faceSize),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: _faceSize),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              // The sharper corner points at the friend.
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(_radius),
                topEnd: Radius.circular(_radius),
                bottomEnd: Radius.circular(_radius),
                bottomStart: Radius.circular(6),
              ),
              border: Border.all(color: AppColors.primaryRing, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text,
                    ),
                  ),
                ),
                if (onListen != null) ...[
                  const SizedBox(width: 8),
                  ListenButton(onPressed: onListen!, tooltip: listenTooltip),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The round "read it to me" button.
class ListenButton extends StatelessWidget {
  const ListenButton({super.key, required this.onPressed, this.tooltip});

  final VoidCallback onPressed;
  final String? tooltip;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_size),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      icon: const Icon(Icons.volume_up_rounded),
    );
  }
}
