import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Splash screen shown while Supabase restores the persisted auth session.
///
/// The GoRouter redirect in [router.dart] keeps the app on this route while
/// [authStateProvider] is in its loading state, then moves the user to
/// `/login` or `/venues` once the session is known.
///
/// Session persistence is handled automatically by `supabase_flutter`:
/// the JWT is stored in `flutter_secure_storage` and restored here on start.
class AuthWrapperScreen extends StatelessWidget {
  const AuthWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      body: Stack(
        children: [
          // Decorative background glow
          Positioned(
            top: -140,
            left: -100,
            right: -100,
            child: Container(
              height: 420,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    primary.withOpacity(0.12),
                    Colors.transparent,
                  ],
                  radius: 0.75,
                ),
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primary.withOpacity(0.22),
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
                const SizedBox(height: 20),

                // App name
                Text(
                  'PlayPal',
                  style: GoogleFonts.outfit(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                    letterSpacing: -1.0,
                  ),
                ),
                const SizedBox(height: 40),

                // Loading indicator
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
