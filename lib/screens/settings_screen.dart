import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../l10n/locale_controller.dart';
import '../services/notification_service.dart';
import '../theme/theme_controller.dart';
import '../widgets/ui_parts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _remindersOn = false;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final on = await NotificationService.instance.isEnabled();
    if (!mounted) return;
    setState(() => _remindersOn = on);
  }

  Future<void> _toggleReminders(bool value) async {
    if (value) {
      final ok = await NotificationService.instance.enableReminders();
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr(context, 'reminders_denied'))),
        );
        return;
      }
    } else {
      await NotificationService.instance.disableReminders();
    }
    if (!mounted) return;
    setState(() => _remindersOn = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentLanguage = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'nav_settings'))),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, mode, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              // ---- Theme ----
              SectionTitle(tr(context, 'theme')),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(Icons.light_mode_rounded),
                          label: Text(tr(context, 'light')),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(Icons.dark_mode_rounded),
                          label: Text(tr(context, 'dark')),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: const Icon(Icons.phone_android_rounded),
                          label: Text(tr(context, 'system')),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (s) => setTheme(s.first),
                    ),
                  ),
                ),
              ),

              // ---- Reminders ----
              SectionTitle(tr(context, 'reminders_title')),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      secondary: const IconBadge(Icons.notifications_active_rounded),
                      title: Text(
                        tr(context, 'reminders_title'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(tr(context, 'reminders_subtitle')),
                      value: _remindersOn,
                      onChanged: (v) => _toggleReminders(v),
                    ),
                    if (_remindersOn) ...[
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        leading: IconBadge(
                          Icons.send_rounded,
                          background: scheme.secondaryContainer,
                          foreground: scheme.onSecondaryContainer,
                        ),
                        title: Text(tr(context, 'reminders_test')),
                        onTap: () => NotificationService.instance.sendTest(),
                      ),
                    ],
                  ],
                ),
              ),

              // ---- Language ----
              SectionTitle(tr(context, 'language')),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < languages.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                        title: Text(
                          languages[i].nativeName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: languages[i].code == currentLanguage
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        trailing: languages[i].code == currentLanguage
                            ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                            : Icon(Icons.circle_outlined, color: scheme.outlineVariant),
                        onTap: () async {
                          await setLocale(languages[i].code);
                          // Reminder text follows the chosen language.
                          await NotificationService.instance.refreshReminders();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
