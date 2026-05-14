import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A generic service for managing app preferences using SharedPreferences
class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  /// Get a string value
  String getString(String key, {String defaultValue = ''}) {
    return _prefs.getString(key) ?? defaultValue;
  }

  /// Set a string value
  Future<bool> setString(String key, String value) {
    return _prefs.setString(key, value);
  }

  /// Get a boolean value
  bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  /// Set a boolean value
  Future<bool> setBool(String key, bool value) {
    return _prefs.setBool(key, value);
  }

  /// Get an integer value
  int getInt(String key, {int defaultValue = 0}) {
    return _prefs.getInt(key) ?? defaultValue;
  }

  /// Set an integer value
  Future<bool> setInt(String key, int value) {
    return _prefs.setInt(key, value);
  }

  /// Get a double value
  double getDouble(String key, {double defaultValue = 0.0}) {
    return _prefs.getDouble(key) ?? defaultValue;
  }

  /// Set a double value
  Future<bool> setDouble(String key, double value) {
    return _prefs.setDouble(key, value);
  }

  /// Get a list of strings
  List<String> getStringList(String key,
      {List<String> defaultValue = const []}) {
    return _prefs.getStringList(key) ?? defaultValue;
  }

  /// Set a list of strings
  Future<bool> setStringList(String key, List<String> value) {
    return _prefs.setStringList(key, value);
  }

  /// Get a JSON object
  Map<String, dynamic>? getJson(String key) {
    final jsonString = _prefs.getString(key);
    if (jsonString == null) return null;

    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Set a JSON object
  Future<bool> setJson(String key, Map<String, dynamic> value) {
    return _prefs.setString(key, json.encode(value));
  }

  /// Remove a value
  Future<bool> remove(String key) {
    return _prefs.remove(key);
  }

  /// Clear all preferences
  Future<bool> clear() {
    return _prefs.clear();
  }
}
