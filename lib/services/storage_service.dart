import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/counter_item.dart';

class StorageService {
  static const String _countersKey = 'counters_list_key';
  static const String _soundKey = 'sound_enabled_key';
  static const String _vibrationKey = 'vibration_enabled_key';
  static const String _darkModeKey = 'dark_mode_key';

  Future<List<CounterItem>> loadCounters() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_countersKey);
    if (jsonString == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => CounterItem.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCounters(List<CounterItem> counters) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(counters.map((c) => c.toJson()).toList());
    await prefs.setString(_countersKey, encoded);
  }

  Future<bool> loadSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundKey) ?? true;
  }

  Future<void> saveSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, enabled);
  }

  Future<bool> loadVibrationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_vibrationKey) ?? true;
  }

  Future<void> saveVibrationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vibrationKey, enabled);
  }

  Future<bool?> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_darkModeKey)) return null;
    return prefs.getBool(_darkModeKey);
  }

  Future<void> saveDarkMode(bool? isDark) async {
    final prefs = await SharedPreferences.getInstance();
    if (isDark == null) {
      await prefs.remove(_darkModeKey);
    } else {
      await prefs.setBool(_darkModeKey, isDark);
    }
  }
}
