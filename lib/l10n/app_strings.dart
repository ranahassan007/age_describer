import 'package:flutter/material.dart';
import 'strings_ar.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_hi.dart';
import 'strings_ur.dart';

const Map<String, Map<String, String>> _allStrings = {
  'en': enStrings,
  'ur': urStrings,
  'ar': arStrings,
  'hi': hiStrings,
  'es': esStrings,
  'fr': frStrings,
};

/// Returns the text for [key] in the language with the given [code].
/// Placeholders like {name} are replaced with the values in [args].
String trFor(String code, String key, [Map<String, String>? args]) {
  var text = _allStrings[code]?[key] ?? enStrings[key] ?? key;
  if (args != null) {
    args.forEach((name, value) {
      text = text.replaceAll('{$name}', value);
    });
  }
  return text;
}

/// Returns the text for [key] in the app's current language.
/// Using the BuildContext makes the screen rebuild when the language changes.
String tr(BuildContext context, String key, [Map<String, String>? args]) {
  final code = Localizations.localeOf(context).languageCode;
  return trFor(code, key, args);
}
