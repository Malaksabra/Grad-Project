import 'dart:ui';

import '../../../core/child/child_gender.dart';
import 'character_colors.dart';
import 'drawing.dart';

/// The hair of the boy and the girl, on the same 200 x 200 board as the head.

/// The hair behind the face. [swing] moves the girl's ponytail, in degrees.
void paintBackHair(Canvas canvas, ChildGender gender, double swing) {
  if (gender == ChildGender.girl) {
    canvas.turnedAround(166, 50, swing * 4, () => _paintPonytail(canvas));
  }
  canvas.fill(
    'M42 100C26 48 60 12 106 12C156 10 186 48 179 98C177 124 168 142 '
    '152 150C148 120 140 96 120 84L54 82Z',
    CharacterColors.hairDark,
  );
}

/// The hair over the face.
void paintFrontHair(Canvas canvas, ChildGender gender, double swing) {
  canvas.turnedAround(
    110,
    60,
    swing,
    () => switch (gender) {
      ChildGender.boy => _paintTousledHair(canvas),
      ChildGender.girl => _paintSmoothHair(canvas),
    },
  );
}

void _paintPonytail(Canvas canvas) {
  canvas
    ..fill(
      'M160 40C186 22 216 44 218 84C220 122 208 152 188 172C190 158 186 '
      '150 180 142C180 150 176 156 170 160C174 130 168 108 162 88C156 70 '
      '152 52 160 40Z',
      CharacterColors.hairDark,
    )
    ..fill(
      'M164 44C186 30 210 50 211 84C212 116 202 142 188 160C190 146 186 '
      '136 180 128C178 104 164 74 164 44Z',
      CharacterColors.hair,
    )
    ..fill(
      'M178 48C196 52 205 72 204 98C200 80 190 66 178 60Z',
      CharacterColors.hairLight,
    )
    ..line('M176 72C188 92 192 112 190 134', CharacterColors.hairDark, 3)
    ..oval(163, 51, 16, 27, CharacterColors.goldDark, turn: -28)
    ..oval(161, 50, 11, 22, CharacterColors.gold, turn: -28);
}

void _paintSmoothHair(Canvas canvas) {
  canvas
    ..fill(
      'M40 112C24 74 38 28 80 14C108 4 142 10 160 32C176 52 182 82 176 '
      '108C174 120 170 128 164 136C166 118 162 108 155 100C146 92 138 80 '
      '134 64C118 76 92 80 70 69C56 77 46 92 40 112Z',
      CharacterColors.hair,
    )
    ..fill(
      'M62 40C78 22 106 16 128 24C106 28 86 42 78 62C68 62 60 52 62 40Z',
      CharacterColors.hairLight,
    )
    ..fill(
      'M136 28C156 38 168 58 169 80C160 62 148 50 134 44C130 38 131 31 '
      '136 28Z',
      CharacterColors.hairLight,
    )
    ..line(
      'M134 64C131 54 132 46 137 38M72 69C79 66 85 60 89 52M118 70C122 '
      '64 124 57 124 50',
      CharacterColors.hairDark,
      3,
    )
    ..fill(
      'M41 108C36 120 37 134 43 146C46 134 46 122 50 108L44 98Z',
      CharacterColors.hair,
    );
}

void _paintTousledHair(Canvas canvas) {
  canvas
    ..fill(
      'M40 104C30 82 32 60 46 44C38 44 34 38 34 31C44 34 52 32 58 27C58 '
      '19 64 11 74 9C74 14 78 16 84 13C98 3 120 2 134 11C132 14 133 17 '
      '138 18C166 26 184 54 181 86C181 104 176 120 165 134C165 118 162 '
      '108 155 100C146 102 138 92 136 80C127 79 119 72 116 63C108 74 95 '
      '80 80 77C85 73 88 69 88 64C76 76 60 79 51 74C45 82 41 92 40 104Z',
      CharacterColors.hair,
    )
    ..fill(
      'M58 44C68 28 92 18 116 22C98 28 84 38 80 56C70 60 58 54 58 44Z',
      CharacterColors.hairLight,
    )
    ..fill(
      'M126 26C148 30 166 48 170 72C158 56 144 46 128 44C122 38 122 32 '
      '126 26Z',
      CharacterColors.hairLight,
    )
    ..line(
      'M89 62C95 51 104 45 116 43M118 62C124 56 134 54 142 58M52 72C56 '
      '65 62 60 70 58',
      CharacterColors.hairDark,
      3,
    );
}
