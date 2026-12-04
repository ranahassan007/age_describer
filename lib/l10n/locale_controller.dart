import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageOption {
  final String code;
  final String nativeName;
  const LanguageOption(this.code, this.nativeName);
}

/// Languages offered in Settings (each shown in its own language).
const List<LanguageOption> languages = [
  LanguageOption('en', 'English'),
  LanguageOption('ur', 'اردو'),
  LanguageOption('ar', 'العربية'),
  LanguageOption('hi', 'हिन्दी'),
  LanguageOption('es', 'Español'),
  LanguageOption('fr', 'Français'),
];

const String _languageKey = 'language';

/// Holds the current language. Changing its value rebuilds the whole app.
final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('en'));

/// Reads the saved language from the phone's storage.
Future<void> loadLocale() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_languageKey);
  if (saved != null && languages.any((l) => l.code == saved)) {
    localeNotifier.value = Locale(saved);
  }
}

/// Applies a new language and saves it for next time.
Future<void> setLocale(String code) async {
  localeNotifier.value = Locale(code);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_languageKey, code);
}
