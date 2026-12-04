import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/birthday.dart';

const String _birthdaysKey = 'birthdays';

/// Loads the saved birthdays from the phone's storage.
Future<List<Birthday>> loadBirthdays() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_birthdaysKey);
  if (raw == null) return [];
  try {
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Birthday.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (_) {
    return [];
  }
}

/// Saves the full list of birthdays.
Future<void> saveBirthdays(List<Birthday> items) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _birthdaysKey,
    jsonEncode(items.map((b) => b.toJson()).toList()),
  );
}
