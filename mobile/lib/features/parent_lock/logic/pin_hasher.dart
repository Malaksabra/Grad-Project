import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Turns a PIN into a salted hash, so the PIN itself is never saved.
///
/// It uses PBKDF2 with HMAC-SHA256. A 4-digit PIN has only 10,000 options,
/// so the hash alone cannot stop someone who copies the stored value from
/// trying them all. The real protection is secure storage plus the lock after
/// wrong tries. The hash makes sure the PIN is never readable as plain text.
///
/// The saved record looks like `pbkdf2-sha256$iterations$salt$hash`, so the
/// number of iterations can be raised later without breaking old records.
class PinHasher {
  const PinHasher({this.iterations = defaultIterations, Random? random})
    : _random = random;

  static const int defaultIterations = 10000;
  static const String _scheme = 'pbkdf2-sha256';
  static const int _saltLength = 16;

  final int iterations;
  final Random? _random;

  /// Hashes [pin] with a new random salt.
  String hash(String pin) {
    final random = _random ?? Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final key = _pbkdf2(utf8.encode(pin), salt, iterations);
    return [
      _scheme,
      '$iterations',
      base64Encode(salt),
      base64Encode(key),
    ].join(r'$');
  }

  /// True when [pin] is the PIN that made [record].
  bool verify(String pin, String record) {
    final parts = record.split(r'$');
    if (parts.length != 4 || parts[0] != _scheme) return false;
    final savedIterations = int.tryParse(parts[1]);
    if (savedIterations == null || savedIterations < 1) return false;
    try {
      final salt = base64Decode(parts[2]);
      final expected = base64Decode(parts[3]);
      final actual = _pbkdf2(utf8.encode(pin), salt, savedIterations);
      return _constantTimeEquals(actual, expected);
    } on FormatException {
      return false;
    }
  }

  // PBKDF2 (RFC 8018) for one block: SHA-256 gives 32 bytes, all we need.
  static List<int> _pbkdf2(List<int> password, List<int> salt, int rounds) {
    final hmac = Hmac(sha256, password);
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = List<int>.of(block);
    for (var round = 1; round < rounds; round++) {
      block = hmac.convert(block).bytes;
      for (var i = 0; i < result.length; i++) {
        result[i] ^= block[i];
      }
    }
    return result;
  }

  // Compares every byte, so the time taken does not tell how many matched.
  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
