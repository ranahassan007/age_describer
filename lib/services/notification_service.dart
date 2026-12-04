import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_strings.dart';
import '../l10n/locale_controller.dart';
import 'birthday_storage.dart';

/// Schedules birthday reminders: one the day before and one on the day,
/// both at 9:00 AM, repeating every year.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _enabledKey = 'reminders_enabled';
  static const int _reminderHour = 9;
  static const int _testId = 999999;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'birthday_reminders',
      'Birthday reminders',
      channelDescription: 'Reminders for saved birthdays',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Sets up the plugin and the phone's time zone. Safe to call many times.
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (e) {
      debugPrint('Could not read the time zone: $e');
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? false;
  }

  Future<void> _setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  /// Asks for notification permission and turns reminders on.
  /// Returns false if the user did not allow notifications.
  Future<bool> enableReminders() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    if (granted == false) return false;
    await _setEnabled(true);
    await refreshReminders();
    return true;
  }

  Future<void> disableReminders() async {
    await init();
    await _plugin.cancelAll();
    await _setEnabled(false);
  }

  /// Rebuilds every reminder from the saved birthdays and the current
  /// language. Call after adding/deleting a birthday or changing language.
  Future<void> refreshReminders() async {
    try {
      if (!await isEnabled()) return;
      await init();
      await _plugin.cancelAll();
      final lang = localeNotifier.value.languageCode;
      final birthdays = await loadBirthdays();
      for (var i = 0; i < birthdays.length; i++) {
        final b = birthdays[i];
        await _schedule(
          id: i * 2,
          when: _nextTime(b.date, daysBefore: 1),
          body: trFor(lang, 'notif_tomorrow', {'name': b.name}),
          lang: lang,
        );
        await _schedule(
          id: i * 2 + 1,
          when: _nextTime(b.date, daysBefore: 0),
          body: trFor(lang, 'notif_today', {'name': b.name}),
          lang: lang,
        );
      }
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  /// Shows a notification right now so the setup can be checked.
  Future<void> sendTest() async {
    await init();
    final lang = localeNotifier.value.languageCode;
    await _plugin.show(
      id: _testId,
      title: trFor(lang, 'notif_title'),
      body: trFor(lang, 'reminders_test_body'),
      notificationDetails: _details,
    );
  }

  /// The next 9:00 AM that is [daysBefore] days before the birthday.
  tz.TZDateTime _nextTime(DateTime birth, {required int daysBefore}) {
    final now = tz.TZDateTime.now(tz.local);
    for (final year in [now.year, now.year + 1, now.year + 2]) {
      final t = tz.TZDateTime(
        tz.local,
        year,
        birth.month,
        birth.day - daysBefore,
        _reminderHour,
      );
      if (t.isAfter(now)) return t;
    }
    return now.add(const Duration(days: 1));
  }

  Future<void> _schedule({
    required int id,
    required tz.TZDateTime when,
    required String body,
    required String lang,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: trFor(lang, 'notif_title'),
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime, // yearly
    );
  }
}
