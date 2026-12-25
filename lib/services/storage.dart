import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Persists the whole [Db] as JSON using shared_preferences.
/// To move to a real backend later, only this class needs to be replaced.
class Storage {
  static const _dbKey = 'talentx_db_v1';
  static const _sessionKey = 'talentx_session_v1';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool loadEnglish() => _prefs.getBool('talentx_english') ?? false;

  Future<void> saveEnglish(bool value) =>
      _prefs.setBool('talentx_english', value);

  Db? loadDb() {
    final raw = _prefs.getString(_dbKey);
    if (raw == null) return null;
    try {
      return Db.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDb(Db db) =>
      _prefs.setString(_dbKey, jsonEncode(db.toJson()));

  String? loadSession() => _prefs.getString(_sessionKey);

  Future<void> saveSession(String? userId) async {
    if (userId == null) {
      await _prefs.remove(_sessionKey);
    } else {
      await _prefs.setString(_sessionKey, userId);
    }
  }
}
