import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/constants.dart';

/// Shared branded logo block rendered on every authentication screen.
///
/// Displays the PlayPal soccer icon inside a radial-gradient glow ring,
/// the app name in the Outfit display font, and an optional [tagline].
class AuthLogo extends StatelessWidget {
  /// Short tagline rendered beneath the app name. Pass `null` to omit.
  final String? tagline;

  const AuthLogo({super.key, this.tagline});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icon inside a soft glow ring
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                primary.withOpacity(0.20),
                primary.withOpacity(0.0),
              ],
            ),
          ),
          child: Icon(
            Icons.sports_soccer_rounded,
            size: 50,
            color: primary,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMd),

        // App name
        Text(
          'PlayPal',
          style: GoogleFonts.outfit(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
            letterSpacing: -1.2,
          ),
        ),

        // Optional tagline
        if (tagline != null) ...[
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            tagline!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
