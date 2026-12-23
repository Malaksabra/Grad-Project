import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';

/// The heading of a part of a routine page, with a short note at its end.
class RoutineHeading extends StatelessWidget {
  const RoutineHeading(this.title, {super.key, this.note});

  final String title;

  /// For example how long the whole routine takes.
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: AppFonts.display,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          if (note != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: IconNote(icon: Icons.schedule_rounded, text: note!),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small icon with a quiet line of text.
class IconNote extends StatelessWidget {
  const IconNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.mutedText),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.mutedText,
            ),
          ),
        ),
      ],
    );
  }
}

/// A small colored label, like "now" on the routine of the moment.
class RoutineTag extends StatelessWidget {
  const RoutineTag(
    this.text, {
    super.key,
    this.background = AppColors.rewardSoft,
    this.foreground = AppColors.onReward,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// The picture of a step, or its icon when it has no picture.
class StepPicture extends StatelessWidget {
  const StepPicture({
    super.key,
    required this.imagePath,
    required this.icon,
    required this.size,
  });

  final String? imagePath;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(icon, size: size * 0.7, color: AppColors.primary);
    final path = imagePath;
    return SizedBox.square(
      dimension: size,
      child: path == null
          ? fallback
          : Image.asset(
              path,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

/// The large button of the routine pages: an icon and a word. The strong one
/// is filled, the other one is an outline.
class RoutineButton extends StatelessWidget {
  const RoutineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isPrimary = true,
  });

  final String label;
  final IconData? icon;
  final bool isPrimary;
  final VoidCallback? onPressed;

  static const Size _minSize = Size(64, 64);
  static const double _fontSize = 18;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 26), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: _fontSize),
          ),
        ),
      ],
    );
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);

    if (isPrimary) {
      return FilledButton(
        style: FilledButton.styleFrom(minimumSize: _minSize, padding: padding),
        onPressed: onPressed,
        child: content,
      );
    }
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: _minSize,
        padding: padding,
        backgroundColor: Colors.white,
      ),
      onPressed: onPressed,
      child: content,
    );
  }
}

/// The message when a routine or an activity is finished.
class RoutineDoneDialog extends StatelessWidget {
  const RoutineDoneDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onClose,
  });

  final String title;
  final String message;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(Icons.star_rounded, size: 72, color: AppColors.reward),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 17, color: AppColors.text),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(160, 56)),
          onPressed: onClose,
          child: const Text('حسناً'),
        ),
      ],
    );
  }
}
