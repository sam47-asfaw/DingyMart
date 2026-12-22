import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON values saved on the device. When the device refuses storage (a
/// private browser window, for example) values last until the app closes.
class LocalStore {
  LocalStore._(this._prefs);

  /// A store that never touches the device.
  LocalStore.inMemory() : _prefs = null;

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = {};

  static Future<LocalStore> open() async {
    try {
      return LocalStore._(await SharedPreferences.getInstance());
    } catch (error) {
      debugPrint('Saving on this device is unavailable: $error');
      return LocalStore.inMemory();
    }
  }

  /// Returns null when nothing is saved or what is saved can't be read.
  Object? read(String key) {
    try {
      final text = _memory[key] ?? _prefs?.getString(key);
      return text == null ? null : jsonDecode(text);
    } catch (error) {
      debugPrint('Ignoring unreadable "$key": $error');
      return null;
    }
  }

  Future<void> write(String key, Object value) async {
    final text = jsonEncode(value);
    _memory[key] = text;
    try {
      await _prefs?.setString(key, text);
    } catch (error) {
      debugPrint('Could not save "$key": $error');
    }
  }

  Future<void> remove(String key) async {
    _memory.remove(key);
    try {
      await _prefs?.remove(key);
    } catch (error) {
      debugPrint('Could not remove "$key": $error');
    }
  }
}
