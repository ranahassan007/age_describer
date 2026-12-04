import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import 'about_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Holds the bottom navigation bar. Each tab has its own Navigator, so pages
/// opened from a tab (Age Calculator, Birthdays, ...) show inside the tab and
/// the bottom bar stays visible on every page.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  final List<GlobalKey<NavigatorState>> _navKeys =
      List.generate(3, (_) => GlobalKey<NavigatorState>());

  Widget _tab(int i, Widget root) {
    return Navigator(
      key: _navKeys[i],
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => root,
      ),
    );
  }

  /// Back button: close the open page first, then go to Home, then exit.
  void _handleBack(bool didPop, Object? result) {
    if (didPop) return;
    final nav = _navKeys[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    } else if (_index != 0) {
      setState(() => _index = 0);
    } else {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(int i) {
    if (i == _index) {
      // Tapping the current tab again goes back to its first page.
      _navKeys[i].currentState?.popUntil((route) => route.isFirst);
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _handleBack,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            _tab(0, const HomeScreen()),
            _tab(1, const SettingsScreen()),
            _tab(2, const AboutScreen()),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _onTabSelected,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: tr(context, 'nav_home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: tr(context, 'nav_settings'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.info_outline_rounded),
              selectedIcon: const Icon(Icons.info_rounded),
              label: tr(context, 'nav_about'),
            ),
          ],
        ),
      ),
    );
  }
}
