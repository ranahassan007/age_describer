import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_logo.dart';
import '../widgets/ui_parts.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String developer = 'RHproductions';
  static const String email = 'ranahassan007@yahoo.com';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final steps = <(IconData, String)>[
      (Icons.person_search_rounded, 'step_1'),
      (Icons.calculate_rounded, 'step_2'),
      (Icons.compare_arrows_rounded, 'step_3'),
      (Icons.cake_rounded, 'step_4'),
      (Icons.notifications_active_rounded, 'step_5'),
      (Icons.share_rounded, 'step_6'),
      (Icons.settings_rounded, 'step_7'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'nav_about'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // ---- Header ----
          GradientCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                const AppLogo(size: 88, ring: true),
                const SizedBox(height: 16),
                const Text(
                  'Age Describer',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(context, 'version'),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),

          // ---- About this app ----
          SectionTitle(tr(context, 'about_this_app')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                tr(context, 'about_description'),
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            ),
          ),

          // ---- How to use ----
          SectionTitle(tr(context, 'how_to_use')),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: Column(
                children: [
                  for (final step in steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconBadge(step.$1, size: 40),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              tr(context, step.$2),
                              style: const TextStyle(fontSize: 14.5, height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---- Developer ----
          SectionTitle(tr(context, 'developed_by')),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: const IconBadge(Icons.code_rounded),
                  title: Text(tr(context, 'developed_by')),
                  subtitle: const Text(
                    developer,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: IconBadge(
                    Icons.email_rounded,
                    background: scheme.secondaryContainer,
                    foreground: scheme.onSecondaryContainer,
                  ),
                  title: Text(tr(context, 'email')),
                  subtitle: const Text(
                    email,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: const Icon(Icons.copy_rounded, size: 20),
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: email));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr(context, 'email_copied'))),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('© RHproductions', style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
