import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// Branded "PlayPal" logo block used on auth screens.
///
/// Renders:
/// - Large football emoji ⚽ inside a light teal circle
/// - "Play" in black + "Pal" in teal + yellow bolt icon
/// - Optional [tagline] text below (with "Book." underlined in yellow)
class AuthLogo extends StatelessWidget {
  final String? tagline;

  /// Diameter of the sport illustration circle. Defaults to 120.
  final double illustrationSize;

  const AuthLogo({
    super.key,
    this.tagline,
    this.illustrationSize = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Sport illustration ───────────────────────────────────────────────
        Container(
          width: illustrationSize,
          height: illustrationSize,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F7F5),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '⚽',
            style: TextStyle(fontSize: illustrationSize * 0.55),
          ),
        ),
        const SizedBox(height: 20),

        // ── "Play" (black) + "Pal" (teal) + ⚡ (yellow) ──────────────────────
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Play',
              style: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                height: 1,
              ),
            ),
            Text(
              'Pal',
              style: GoogleFonts.inter(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
                height: 1,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.bolt_rounded,
              color: AppColors.secondary,
              size: 28,
            ),
          ],
        ),

        // ── Tagline ─────────────────────────────────────────────────────────
        if (tagline != null) ...[
          const SizedBox(height: 6),
          _TaglineText(tagline: tagline!),
        ],
      ],
    );
  }
}

/// Renders the tagline with "Book." underlined in yellow.
class _TaglineText extends StatelessWidget {
  final String tagline;
  const _TaglineText({required this.tagline});

  @override
  Widget build(BuildContext context) {
    // Split around "Book." to render it with a yellow underline
    if (tagline.contains('Book.')) {
      final parts = tagline.split('Book.');
      return Text.rich(
        TextSpan(
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
          children: [
            TextSpan(text: parts.first),
            TextSpan(
              text: 'Book.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.secondary,
                decorationThickness: 2,
              ),
            ),
            if (parts.length > 1) TextSpan(text: parts.last),
          ],
        ),
        textAlign: TextAlign.center,
      );
    }

    return Text(
      tagline,
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
    );
  }
}
