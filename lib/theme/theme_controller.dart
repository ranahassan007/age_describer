import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _themeKey = 'theme_mode';

/// Holds the current theme mode. Changing its value rebuilds the whole app.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

/// Reads the saved theme from the phone's storage.
Future<void> loadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_themeKey);
  themeNotifier.value = ThemeMode.values.firstWhere(
    (m) => m.name == saved,
    orElse: () => ThemeMode.light,
  );
}

/// Applies a new theme and saves it for next time.
Future<void> setTheme(ThemeMode mode) async {
  themeNotifier.value = mode;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_themeKey, mode.name);
}
