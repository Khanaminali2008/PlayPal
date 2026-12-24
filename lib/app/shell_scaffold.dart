import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart';

/// Persistent shell scaffold shown for all main-app tabs.
///
/// Uses a custom [BottomNavigationBar] styled to the PlayPal design:
/// - White background, top 1px grey border
/// - Active tab: teal icon + teal label + small teal dot above icon
/// - Inactive tab: grey icon + grey label
class ShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ShellScaffold({super.key, required this.navigationShell});

  static const _tabs = [
    _TabItem(icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded, label: 'Explore'),
    _TabItem(icon: Icons.sports_outlined, activeIcon: Icons.sports_rounded, label: 'Matches'),
    _TabItem(icon: Icons.groups_outlined, activeIcon: Icons.groups_rounded, label: 'Teams'),
    _TabItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today_rounded, label: 'Bookings'),
    _TabItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _PlayPalNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTabTapped,
        tabs: _tabs,
      ),
    );
  }

  void _onTabTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

// ── Custom Nav Bar ────────────────────────────────────────────────────────────

class _PlayPalNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<_TabItem> tabs;

  const _PlayPalNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 64 + bottomPadding,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: Row(
          children: List.generate(tabs.length, (i) {
            final tab = tabs[i];
            final isActive = i == currentIndex;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Teal dot indicator above active icon
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: isActive ? 4 : 0,
                      height: isActive ? 4 : 0,
                      margin: const EdgeInsets.only(bottom: 3),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    // Icon
                    Icon(
                      isActive ? tab.activeIcon : tab.icon,
                      size: 22,
                      color: isActive ? AppColors.primary : const Color(0xFFBDBDBD),
                    ),
                    const SizedBox(height: 3),
                    // Label
                    Text(
                      tab.label,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isActive ? AppColors.primary : const Color(0xFFBDBDBD),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _TabItem({required this.icon, required this.activeIcon, required this.label});
}
