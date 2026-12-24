import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Decorative background layer used on all auth screens.
///
/// Renders:
/// - A teal blob in the top-left corner
/// - A yellow blob in the bottom-right corner
/// - 8 small scattered dots alternating teal and yellow
///
/// Usage — place as first child of a [Stack]:
/// ```dart
/// Stack(
///   children: [
///     const AuthDecorationWidget(),
///     // ... your screen content
///   ],
/// )
/// ```
class AuthDecorationWidget extends StatelessWidget {
  const AuthDecorationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Teal blob — top left ─────────────────────────────────────────────
        Positioned(
          top: -20,
          left: -20,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.only(
                bottomRight: Radius.circular(100),
              ),
            ),
          ),
        ),

        // ── Yellow blob — bottom right ───────────────────────────────────────
        Positioned(
          bottom: -20,
          right: -20,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(100),
              ),
            ),
          ),
        ),

        // ── Scattered dots ───────────────────────────────────────────────────
        // Top-right cluster
        const Positioned(top: 60, right: 40, child: _Dot(teal: true)),
        const Positioned(top: 100, right: 80, child: _Dot(teal: false)),
        const Positioned(top: 140, right: 30, child: _Dot(teal: true)),

        // Left-side cluster
        const Positioned(top: 220, left: 20, child: _Dot(teal: false)),
        const Positioned(top: 260, left: 50, child: _Dot(teal: true)),

        // Bottom-left cluster
        const Positioned(bottom: 160, left: 30, child: _Dot(teal: false)),
        const Positioned(bottom: 120, left: 70, child: _Dot(teal: true)),

        // Center-right
        const Positioned(bottom: 200, right: 50, child: _Dot(teal: false)),
      ],
    );
  }
}

/// Single 6px decorative dot, either teal or yellow at 0.2 opacity.
class _Dot extends StatelessWidget {
  final bool teal;
  const _Dot({required this.teal});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (teal ? AppColors.primary : AppColors.secondary)
            .withValues(alpha: 0.25),
      ),
    );
  }
}
