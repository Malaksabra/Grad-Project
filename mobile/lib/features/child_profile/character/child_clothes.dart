import 'dart:ui';

import '../../../core/child/child_gender.dart';
import 'character_colors.dart';
import 'drawing.dart';

/// What the child wears, from the neck down to the hip.
void paintClothes(Canvas canvas, ChildGender gender) => switch (gender) {
  ChildGender.boy => _paintHoodie(canvas),
  ChildGender.girl => _paintPinafore(canvas),
};

void _paintHoodie(Canvas canvas) {
  canvas
    ..fill(
      'M-10-52C6-58 26-56 29-44C31-36 24-31 14-32L-8-40Z',
      CharacterColors.tealDark,
    )
    ..fill(
      'M-17-36C-18-47-11-51 0-51H9C19-51 24-45 24-35C25-20 25-10 24 4C14 '
      '8-8 8-18 4C-20-10-18-22-17-36Z',
      CharacterColors.teal,
    )
    ..fill(
      'M12-50C20-50 24-45 24-35C25-20 25-10 24 4C20 6 15 7 10 7C16-8 '
      '17-30 12-50Z',
      CharacterColors.tealShade,
    )
    ..fill('M-15-10C-9-13 3-13 8-10L11 1H-16Z', CharacterColors.tealLight)
    ..line('M-15-9L-16 0M8-9L11 0', CharacterColors.tealShade, 1.6)
    ..fill(
      'M-18.5 1C-8 5 14 5 24.5 1V7C14 11-8 11-18.5 7Z',
      CharacterColors.tealDark,
    )
    ..fill(
      'M-15-47C-8-38 8-37 20-45C16-53-10-54-15-47Z',
      CharacterColors.tealDark,
    )
    ..line('M-11-41V-30M-5-40V-28', CharacterColors.cream, 2)
    ..oval(-11, -29, 3.4, 4.4, CharacterColors.gold)
    ..oval(-5, -27, 3.4, 4.4, CharacterColors.gold);
}

void _paintPinafore(Canvas canvas) {
  canvas
    ..fill(
      'M-17-36C-18-47-11-51 0-51H9C19-51 24-45 24-35L23-8H-17Z',
      CharacterColors.sand,
    )
    ..fill(
      'M12-50C20-50 24-45 24-35L23-8H14C17-24 17-38 12-50Z',
      CharacterColors.sandShade,
    )
    ..line('M-11-34L-9-48M14-34L12-48', CharacterColors.teal, 5)
    ..fill(
      'M-15-34C-6-31 8-31 17-34L23.5-6C27 3 31 9 33 14C18 21-14 21-28 14'
      'C-25 9-20 2-17.5-7Z',
      CharacterColors.teal,
    )
    ..fill(
      'M12-33L17-34L23.5-6C27 3 31 9 33 14C28 16.5 22 18 16 18.700C19 2 '
      '17-18 12-33Z',
      CharacterColors.tealShade,
    )
    ..fill(
      'M-28 14C-14 21 18 21 33 14L34 18.5C18 25.5-14 25.5-29 18.5Z',
      CharacterColors.tealDark,
    )
    ..fill('M-10-14H6V-6C6 1-10 1-10-6Z', CharacterColors.tealLight)
    ..line('M-10-13.5H6', CharacterColors.cream, 2)
    ..line('M-15 1L-19 15M4 4V18', CharacterColors.tealShade, 1.6)
    ..oval(-11, -33, 4.6, 4.6, CharacterColors.gold)
    ..oval(14, -33, 4.6, 4.6, CharacterColors.gold)
    ..fill(
      'M-14-48C-7-40 9-39 19-46C15-54-9-55-14-48Z',
      CharacterColors.goldDark,
    );
}
