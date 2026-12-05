import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/finance_data.dart';
import '../models/user_account.dart';

/// Persistence layer (part of the Model side). Swap this out for SQLite or a
/// remote API without touching controllers or views.
class StorageService {
  StorageService(this._prefs);

  static const _usersKey = 'users';
  static const _sessionKey = 'session_user';
  static String _dataKey(String username) => 'data_$username';

  final SharedPreferences _prefs;

  static Future<StorageService> init() async =>
      StorageService(await SharedPreferences.getInstance());

  // ----- accounts & session -----

  Map<String, UserAccount> readUsers() {
    final raw = jsonDecode(_prefs.getString(_usersKey) ?? '{}') as Map<String, dynamic>;
    return raw.map((name, json) =>
        MapEntry(name, UserAccount.fromJson(name, json as Map<String, dynamic>)));
  }

  Future<void> saveUser(UserAccount user) async {
    final users = readUsers()..[user.username] = user;
    await _prefs.setString(
      _usersKey,
      jsonEncode(users.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  String? get sessionUser => _prefs.getString(_sessionKey);

  Future<void> saveSession(String username) => _prefs.setString(_sessionKey, username);

  Future<void> clearSession() => _prefs.remove(_sessionKey);

  // ----- finance data -----

  FinanceData readFinance(String username) {
    final raw = _prefs.getString(_dataKey(username));
    if (raw == null) return const FinanceData();
    return FinanceData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveFinance(String username, FinanceData data) =>
      _prefs.setString(_dataKey(username), jsonEncode(data.toJson()));
}
