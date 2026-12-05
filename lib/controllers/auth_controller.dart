import 'package:flutter/foundation.dart';

import '../core/password_hasher.dart';
import '../models/user_account.dart';
import '../services/storage_service.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._storage) : currentUser = _storage.sessionUser;

  final StorageService _storage;
  String? currentUser;

  /// Returns an error message, or null on success.
  Future<String?> register(String username, String password) async {
    final name = username.trim().toLowerCase();
    if (name.length < 3) return 'Username must be at least 3 characters.';
    if (password.length < 6) return 'Password must be at least 6 characters.';
    if (_storage.readUsers().containsKey(name)) return 'Username already taken.';

    final salt = PasswordHasher.newSalt();
    await _storage.saveUser(UserAccount(
      username: name,
      salt: salt,
      passwordHash: PasswordHasher.hash(salt, password),
    ));
    await _startSession(name);
    return null;
  }

  /// Returns an error message, or null on success.
  Future<String?> login(String username, String password) async {
    final name = username.trim().toLowerCase();
    final user = _storage.readUsers()[name];
    if (user == null || user.passwordHash != PasswordHasher.hash(user.salt, password)) {
      return 'Invalid username or password.';
    }
    await _startSession(name);
    return null;
  }

  Future<void> logout() async {
    await _storage.clearSession();
    currentUser = null;
    notifyListeners();
  }

  Future<void> _startSession(String name) async {
    await _storage.saveSession(name);
    currentUser = name;
    notifyListeners();
  }
}
