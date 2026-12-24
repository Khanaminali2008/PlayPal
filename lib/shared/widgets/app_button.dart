import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';

/// Versatile button widget with three style variants.
///
/// Usage:
/// ```dart
/// AppButton(label: 'Let\'s Play!', onPressed: () {})
/// AppButton.secondary(label: 'Sign Up', onPressed: () {})
/// AppButton.outline(label: 'Cancel', onPressed: () {})
/// ```
enum AppButtonVariant { primary, secondary, outline }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? leadingIcon;
  final AppButtonVariant variant;

  /// Teal background, white text (default).
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
    this.variant = AppButtonVariant.primary,
  });

  /// Yellow background, dark text.
  const AppButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
  }) : variant = AppButtonVariant.secondary;

  /// White background with teal border + teal text.
  const AppButton.outline({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
  }) : variant = AppButtonVariant.outline;

  // ── Colors per variant ────────────────────────────────────────────────────

  Color get _bgColor {
    if (onPressed == null && !isLoading) return AppColors.border;
    return switch (variant) {
      AppButtonVariant.primary => AppColors.primary,
      AppButtonVariant.secondary => AppColors.secondary,
      AppButtonVariant.outline => AppColors.surface,
    };
  }

  Color get _fgColor {
    if (onPressed == null && !isLoading) return AppColors.textHint;
    return switch (variant) {
      AppButtonVariant.primary => AppColors.textOnPrimary,
      AppButtonVariant.secondary => AppColors.textOnSecondary,
      AppButtonVariant.outline => AppColors.primary,
    };
  }

  BorderSide get _border => variant == AppButtonVariant.outline
      ? const BorderSide(color: AppColors.primary, width: 1.5)
      : BorderSide.none;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _fgColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: AppSizes.iconM, color: _fgColor),
                const SizedBox(width: AppSizes.spaceS),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _fgColor,
                ),
              ),
            ],
          );

    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _bgColor,
          foregroundColor: _fgColor,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textHint,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM + 2),
            side: _border,
          ),
        ),
        child: child,
      ),
    );
  }
}
