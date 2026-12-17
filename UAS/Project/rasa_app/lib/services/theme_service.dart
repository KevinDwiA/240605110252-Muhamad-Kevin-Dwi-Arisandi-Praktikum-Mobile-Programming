import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const String _key = 'rasa_dark_mode';

  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static bool get isDark => mode.value == ThemeMode.dark;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final darkMode = prefs.getBool(_key) ?? false;

    mode.value = darkMode ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setDarkMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(
      _key,
      enabled,
    );

    if (!saved) {
      throw Exception('Gagal menyimpan pilihan tema.');
    }

    mode.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggle() async {
    await setDarkMode(!isDark);
  }
}
