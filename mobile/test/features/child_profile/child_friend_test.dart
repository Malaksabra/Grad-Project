import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/child_profile/character/child_friend.dart';
import 'package:grad_project/features/child_profile/character/child_pose.dart';
import 'package:grad_project/features/child_profile/character/drawing.dart';
import 'package:grad_project/features/child_profile/current_child.dart';
import 'package:grad_project/features/child_profile/models/child_profile.dart';

void main() {
  tearDown(() => CurrentChild.instance.value = null);

  testWidgets('the friend changes at once with the saved gender', (
    tester,
  ) async {
    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.boy);
    await tester.pumpWidget(const Center(child: ChildFriendFace(size: 80)));
    final paint = find.descendant(
      of: find.byType(ChildFriendFace),
      matching: find.byType(CustomPaint),
    );
    final boy = tester.widget<CustomPaint>(paint).painter!;

    CurrentChild.instance.value = const ChildProfile(gender: ChildGender.girl);
    await tester.pump();

    final girl = tester.widget<CustomPaint>(paint).painter!;
    expect(girl.shouldRepaint(boy), isTrue);
  });

  testWidgets('both friends are drawn in every pose', (tester) async {
    for (final gender in ChildGender.values) {
      for (final pose in const [ChildPose.standing, ChildPose.waving]) {
        await tester.pumpWidget(
          Center(
            child: ChildFriend(height: 180, gender: gender, pose: pose),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  test('a path with an unknown command is refused', () {
    expect(() => svgPath('M0 0A1 1'), throwsFormatException);
  });

  test('repeated numbers continue the last command', () {
    expect(
      svgPath('M0 0L10 0 10 20Z').getBounds(),
      const Rect.fromLTRB(0, 0, 10, 20),
    );
  });
}
