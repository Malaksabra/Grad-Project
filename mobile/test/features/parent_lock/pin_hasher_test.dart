import 'package:flutter_test/flutter_test.dart';
import 'package:grad_project/features/parent_lock/logic/pin_hasher.dart';

void main() {
  const hasher = PinHasher(iterations: 100);

  test('the saved record never contains the PIN', () {
    final record = hasher.hash('2468');

    expect(record, isNot(contains('2468')));
    expect(record, startsWith(r'pbkdf2-sha256$100$'));
  });

  test('the right PIN is accepted', () {
    expect(hasher.verify('2468', hasher.hash('2468')), isTrue);
  });

  test('a wrong PIN is refused', () {
    expect(hasher.verify('2469', hasher.hash('2468')), isFalse);
  });

  test('the same PIN gives a different record each time (new salt)', () {
    expect(hasher.hash('1111'), isNot(hasher.hash('1111')));
  });

  test('a record made with other iterations still works', () {
    final oldRecord = const PinHasher(iterations: 5).hash('1357');

    expect(hasher.verify('1357', oldRecord), isTrue);
  });

  test('a broken record is refused, not crashed on', () {
    expect(hasher.verify('1234', 'not a record'), isFalse);
    expect(hasher.verify('1234', r'pbkdf2-sha256$x$abc$def'), isFalse);
    expect(hasher.verify('1234', r'pbkdf2-sha256$10$%%%$%%%'), isFalse);
  });
}
