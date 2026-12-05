import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Demo-level salted hashing. For production, hash on a server with
/// bcrypt/argon2 instead.
class PasswordHasher {
  const PasswordHasher._();

  static String newSalt() {
    final rnd = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => rnd.nextInt(256)));
  }

  static String hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt$password')).toString();
}
