import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../widgets/app_logo.dart';
import '../widgets/ui_parts.dart';
import 'age_calculator_screen.dart';
import 'age_describer_screen.dart';
import 'age_difference_screen.dart';
import 'birthdays_screen.dart';

class _Feature {
  final IconData icon;
  final String titleKey;
  final Widget page;
  final Color background;
  final Color foreground;
  const _Feature(this.icon, this.titleKey, this.page, this.background, this.foreground);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final features = [
      _Feature(Icons.person_search_rounded, 'btn_describer',
          const AgeDescriberScreen(), scheme.primaryContainer, scheme.onPrimaryContainer),
      _Feature(Icons.calculate_rounded, 'btn_calculator',
          const AgeCalculatorScreen(), scheme.secondaryContainer, scheme.onSecondaryContainer),
      _Feature(Icons.compare_arrows_rounded, 'btn_difference',
          const AgeDifferenceScreen(), scheme.tertiaryContainer, scheme.onTertiaryContainer),
      _Feature(Icons.cake_rounded, 'btn_birthdays',
          const BirthdaysScreen(), scheme.primaryContainer, scheme.onPrimaryContainer),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            GradientCard(
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  const AppLogo(size: 64, ring: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Age Describer',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tr(context, 'home_tagline'),
                          style: TextStyle(
                            height: 1.3,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.95,
              children: [
                for (final f in features)
                  _FeatureCard(
                    feature: f,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => f.page),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final _Feature feature;
  final VoidCallback onTap;
  const _FeatureCard({required this.feature, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: cardSurface(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconBadge(
                feature.icon,
                size: 52,
                background: feature.background,
                foreground: feature.foreground,
              ),
              Text(
                tr(context, feature.titleKey),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
