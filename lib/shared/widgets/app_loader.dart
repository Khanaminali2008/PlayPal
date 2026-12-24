import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Full-screen loading overlay with a centred teal progress indicator.
///
/// Wrap around a widget tree or show it as an overlay during async operations.
class AppLoader extends StatelessWidget {
  /// Whether the loader is visible. If false, renders an empty [SizedBox].
  final bool isVisible;

  const AppLoader({super.key, this.isVisible = true});

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    return Container(
      color: Colors.white.withValues(alpha: 0.7),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 3,
      ),
    );
  }
}

/// Simple inline loader — small centred progress indicator, no overlay.
class InlineLoader extends StatelessWidget {
  const InlineLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
