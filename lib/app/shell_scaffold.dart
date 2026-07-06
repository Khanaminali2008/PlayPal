import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Persistent shell scaffold shown for all main-app tabs.
///
/// Uses Material 3 [NavigationBar] to switch between the five
/// top-level branches of the [StatefulShellRoute]:
///   0 → /venues   (Explore)
///   1 → /matches  (Matches)
///   2 → /teams    (Teams)
///   3 → /bookings (Bookings)
///   4 → /profile  (Profile)
///
/// Each branch maintains its own navigator stack, so navigating
/// between tabs preserves scroll position and sub-routes.
class ShellScaffold extends StatelessWidget {
  /// The active branch navigator from [StatefulShellRoute].
  final StatefulNavigationShell navigationShell;

  const ShellScaffold({
    super.key,
    required this.navigationShell,
  });

  static const _tabs = [
    _TabItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
    ),
    _TabItem(
      icon: Icons.sports_outlined,
      activeIcon: Icons.sports_rounded,
      label: 'Matches',
    ),
    _TabItem(
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_rounded,
      label: 'Teams',
    ),
    _TabItem(
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
      label: 'Bookings',
    ),
    _TabItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTabTapped,
        animationDuration: const Duration(milliseconds: 300),
        destinations: _tabs
            .map(
              (t) => NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.activeIcon),
                label: t.label,
              ),
            )
            .toList(),
      ),
    );
  }

  void _onTabTapped(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active tab again pops the branch stack back to root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _TabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
