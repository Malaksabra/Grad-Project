import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../child_profile/character/drawing.dart';
import 'child_place.dart';

/// The picture of one place on the child's map: a tree with speech bubbles,
/// a house with a clock, or a play tent. It has no background of its own.
class PlaceArt extends StatelessWidget {
  const PlaceArt(this.place, {super.key});

  final ChildPlace place;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(painter: _PlacePainter(place)),
      ),
    );
  }
}

class _PlacePainter extends CustomPainter {
  const _PlacePainter(this.place);

  final ChildPlace place;

  // The pictures are made on a 200 x 200 board and stand on its line 178.
  static const double _board = 200;

  static const Color _teal = AppColors.primary;
  static const Color _tealDark = AppColors.primaryDark;
  static const Color _tealMiddle = Color(0xFF5C9BA4);
  static const Color _gold = AppColors.secondary;
  static const Color _goldDark = Color(0xFFC98B3D);
  static const Color _goldLight = AppColors.rewardRing;
  static const Color _paper = AppColors.rewardSoft;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / _board)
      ..oval(100, 178, 176, 22, _tealDark.withValues(alpha: 0.12));
    switch (place) {
      case ChildPlace.talking:
        _tree(canvas);
      case ChildPlace.myDay:
        _house(canvas);
      case ChildPlace.playing:
        _tent(canvas);
    }
  }

  void _tree(Canvas canvas) {
    canvas
      ..fill(
        'M88 178C94 150 92 130 88 112H112C108 130 106 150 114 178Z',
        const Color(0xFF8A5A35),
      )
      ..fill(
        'M102 178C104 150 106 130 104 112H112C108 130 106 150 114 178Z',
        const Color(0xFF6B4326),
      )
      ..oval(62, 82, 80, 80, _teal)
      ..oval(138, 82, 80, 80, _teal)
      ..oval(100, 54, 92, 92, _teal)
      ..oval(100, 96, 76, 76, _teal)
      ..oval(82, 40, 32, 32, _tealMiddle)
      ..oval(48, 72, 22, 22, _tealMiddle)
      ..roundedBox(const Rect.fromLTWH(44, 50, 70, 46), 18, Colors.white)
      ..fill('M56 90H76L58 110Z', Colors.white);
    for (final x in const [62.0, 79.0, 96.0]) {
      canvas.oval(x, 73, 10, 10, _teal);
    }
    canvas
      ..roundedBox(const Rect.fromLTWH(104, 86, 54, 36), 15, _paper)
      ..fill('M132 118H148L148 134Z', _paper)
      ..fill(
        'M131 112C115.7 102.1 123.8 91.3 131 99.4C138.2 91.3 146.3 102.1 131 '
        '112Z',
        _gold,
      );
  }

  void _house(Canvas canvas) {
    canvas
      ..roundedBox(const Rect.fromLTWH(38, 86, 124, 92), 4, _paper)
      ..fill(
        'M118 86H162V174Q162 178 158 178H118Z',
        _goldLight.withValues(alpha: 0.6),
      )
      ..roundedBox(const Rect.fromLTWH(136, 34, 18, 40), 2, _goldDark)
      ..fill('M22 92L100 26L178 92Q182 100 172 100H28Q18 100 22 92Z', _gold)
      ..fill(
        'M100 26L178 92Q182 100 172 100H118Z',
        _goldDark.withValues(alpha: 0.6),
      )
      ..roundedBox(const Rect.fromLTWH(84, 122, 34, 56), 6, _teal)
      ..oval(110, 151, 6, 6, _goldLight)
      ..roundedBox(const Rect.fromLTWH(50, 114, 24, 26), 4, Colors.white)
      ..line('M62 114V140M50 127H74', _goldDark, 3)
      ..roundedBox(const Rect.fromLTWH(128, 114, 24, 26), 4, Colors.white)
      ..line('M140 114V140M128 127H152', _goldDark, 3)
      ..oval(100, 68, 30, 30, Colors.white)
      ..line('M100 68V59M100 68L106 71', _tealDark, 3.4);
  }

  void _tent(Canvas canvas) {
    canvas
      ..fill('M100 30L184 96L172 178H28L16 96Z', Colors.white)
      ..fill('M100 30L58 96L66 178H28L16 96Z', _tealMiddle)
      ..fill('M100 30L142 96L134 178H172L184 96Z', _teal)
      ..fill(
        'M100 30L58 96Q72 110 86 96Q100 110 114 96Q128 110 142 96Z',
        _paper,
      )
      ..fill(
        'M16 96Q27 111 37 97Q48 111 58 96L100 30Z',
        const Color(0xFF4A8C96),
      )
      ..fill('M184 96Q173 111 163 97Q152 111 142 96L100 30Z', _tealDark)
      ..fill('M100 108Q124 140 126 178H74Q76 140 100 108Z', _tealDark)
      ..line('M100 30V10', _tealDark, 4)
      ..fill('M100 8L126 16L100 24Z', _gold)
      ..oval(152, 164, 30, 30, _gold)
      ..fill('M139 157Q152 165 165 157L166 160Q152 169 138 160Z', Colors.white)
      ..oval(48, 168, 20, 20, _goldLight);
  }

  @override
  bool shouldRepaint(covariant _PlacePainter oldDelegate) =>
      place != oldDelegate.place;
}
