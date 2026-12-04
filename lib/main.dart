import 'package:flutter/material.dart';
import 'app.dart';
import 'l10n/locale_controller.dart';
import 'services/notification_service.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadTheme(); // restore the saved theme
  await loadLocale(); // restore the saved language
  await NotificationService.instance.init();
  runApp(const AgeDescriberApp());
  // Keep reminders up to date (e.g. after a phone restart or app update).
  NotificationService.instance.refreshReminders();
}
