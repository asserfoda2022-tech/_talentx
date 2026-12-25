import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Local-only password hashing for the offline demo.
/// In production, move authentication to a backend (bcrypt/argon2 + HTTPS).
class Security {
  static final Random _rnd = Random.secure();

  static String newSalt() =>
      base64UrlEncode(List<int>.generate(12, (_) => _rnd.nextInt(256)));

  static String hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  static String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}${_rnd.nextInt(9999)}';
}
