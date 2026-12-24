import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/auth_wrapper_screen.dart';
import '../features/auth/presentation/screens/complete_profile_screen.dart';
import '../features/auth/presentation/screens/email_verification_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/bookings/domain/entities/booking.dart' as booking_entity;
import '../features/bookings/presentation/screens/booking_detail_screen.dart';
import '../features/bookings/presentation/screens/bookings_screen.dart';
import '../features/bookings/presentation/screens/slots_screen.dart';
import '../features/matches/domain/entities/match.dart' as match_entity;
import '../features/matches/presentation/screens/create_match_screen.dart';
import '../features/matches/presentation/screens/match_detail_screen.dart';
import '../features/matches/presentation/screens/matches_screen.dart';
import '../features/owner_dashboard/presentation/screens/owner_dashboard_screen.dart';
import '../features/profile/domain/entities/profile.dart';
import '../features/profile/domain/entities/user_sport.dart';
import '../features/profile/presentation/screens/add_sport_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/teams/domain/entities/team.dart' as team_entity;
import '../features/teams/presentation/screens/create_team_screen.dart';
import '../features/teams/presentation/screens/team_detail_screen.dart';
import '../features/teams/presentation/screens/teams_screen.dart';
import '../features/venues/presentation/screens/venue_detail_screen.dart';
import '../features/venues/presentation/screens/venues_screen.dart';
import 'routes.dart';
import 'shell_scaffold.dart';

// ── Reactive GoRouter refresh listenable ─────────────────────────────────────

/// Bridges Riverpod auth, verification, and onboarding providers to GoRouter's
/// [GoRouter.refreshListenable] without rebuilding the [GoRouter] instance on
/// every state change.
class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

// ── Router ───────────────────────────────────────────────────────────────────

/// Reactive [GoRouter] instance provided through Riverpod.
///
/// ### Route structure
/// ```
/// /                        → AuthWrapperScreen (splash / session restore)
/// /login                   → LoginScreen
/// /signup                  → SignupScreen
/// /verify-email            → EmailVerificationScreen
/// /auth-callback           → AuthWrapperScreen (fallback deep-link landing)
/// /onboarding              → CompleteProfileScreen (verified, profile setup)
/// /forgot-password         → ForgotPasswordScreen
/// /owner-dashboard         → OwnerDashboardScreen  (protected)
/// [StatefulShellRoute]     → ShellScaffold with NavigationBar
///   branch 0: /venues      → VenuesScreen
///             /venues/:id  → VenueDetailScreen
///             /bookings/slots → SlotsScreen
///   branch 1: /matches     → MatchesScreen
///             /matches/create
///             /matches/:matchId
///   branch 2: /teams       → TeamsScreen
///             /teams/create
///             /teams/:teamId
///   branch 3: /bookings    → BookingsScreen
///             /bookings/:bookingId
///   branch 4: /profile     → ProfileScreen
///             /profile/edit
///             /profile/add-sport
/// ```
///
/// ### Auth & verification redirect logic
/// 1. **Loading** — session restoration in progress → hold on `/` (splash).
/// 2. **Not logged in** — protected paths redirect to `/login`; splash resumes
///    `/verify-email` if a pending signup verification exists, else `/login`.
/// 3. **Logged in, email unverified** — block protected paths and route to
///    `/verify-email`.
/// 4. **Logged in, email verified, needs onboarding** — route to `/onboarding`
///    (while allowing `/verify-email` to show its brief verified confirmation).
/// 5. **Logged in, verified, onboarding complete** — route away from public
///    auth/splash/onboarding paths to `/venues`.
final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  // Keep deep-link callback error listener active from startup.
  ref.listen(authCallbackErrorProvider, (_, __) {
    refreshNotifier.refresh();
  });

  ref.listen(authStateProvider, (_, __) {
    refreshNotifier.refresh();
  });

  ref.listen(pendingVerificationProvider, (_, __) {
    refreshNotifier.refresh();
  });

  ref.listen(onboardingStatusProvider, (_, __) {
    refreshNotifier.refresh();
  });

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: refreshNotifier,

    // ── Global redirect guard ───────────────────────────────────────────────
    redirect: (BuildContext context, GoRouterState state) {
      final authState = ref.read(authStateProvider);
      final loc = state.matchedLocation;

      // 1. Session still restoring — hold on splash / callback screen.
      if (authState.isLoading) {
        return (loc == AppRoutes.splash || loc == AppRoutes.authCallback)
            ? null
            : AppRoutes.splash;
      }

      final user = authState.valueOrNull;

      final isPublicAuthRoute = loc == AppRoutes.login ||
          loc == AppRoutes.signup ||
          loc == AppRoutes.forgotPassword ||
          loc == AppRoutes.verifyEmail ||
          loc == AppRoutes.authCallback;

      // 2. Not logged in → enforce authentication.
      if (user == null) {
        if (loc == AppRoutes.splash || loc == AppRoutes.authCallback) {
          final pendingAsync = ref.read(pendingVerificationProvider);
          if (pendingAsync.isLoading) {
            return loc == AppRoutes.splash ? null : AppRoutes.splash;
          }
          if (pendingAsync.valueOrNull != null) {
            return AppRoutes.verifyEmail;
          }
          return AppRoutes.login;
        }

        if (!isPublicAuthRoute) {
          return AppRoutes.login;
        }
        return null;
      }

      // 3. Session exists, but email is NOT confirmed → block protected app.
      if (!user.isEmailVerified) {
        if (loc == AppRoutes.verifyEmail || loc == AppRoutes.login) {
          return null;
        }
        return AppRoutes.verifyEmail;
      }

      // 4. Verified user currently watching EmailVerificationScreen → let the
      //    screen display its verified checkmark before smoothly navigating.
      if (loc == AppRoutes.verifyEmail) {
        return null;
      }

      // 5. Verified user → check whether initial profile setup is required.
      final onboardingState = ref.read(onboardingStatusProvider);
      if (onboardingState.isLoading) {
        if (loc == AppRoutes.splash ||
            loc == AppRoutes.onboarding ||
            loc == AppRoutes.authCallback) {
          return null;
        }
        return AppRoutes.splash;
      }

      final needsOnboarding =
          onboardingState.valueOrNull == OnboardingStatus.needsOnboarding;

      if (needsOnboarding) {
        return loc == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      // 6. Verified and onboarded → leave auth/splash/onboarding screens.
      if (loc == AppRoutes.splash ||
          loc == AppRoutes.onboarding ||
          isPublicAuthRoute) {
        return AppRoutes.venues;
      }

      return null;
    },

    // ── Unknown-route handler ───────────────────────────────────────────────
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.link_off_rounded, size: 64),
            const SizedBox(height: 16),
            Text(
              'No route for "${state.uri.path}"',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(AppRoutes.venues),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),

    routes: [
      // ── Splash & Deep-Link Callback Fallback ───────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const AuthWrapperScreen(),
      ),
      GoRoute(
        path: AppRoutes.authCallback,
        name: 'auth-callback',
        builder: (context, state) => const AuthWrapperScreen(),
      ),

      // ── Auth (public, no shell) ─────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          return LoginScreen(
            initialEmail: args?['email'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: 'verify-email',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          return EmailVerificationScreen(
            email: args?['email'] as String?,
            fullName: args?['fullName'] as String?,
            justSignedUp: args?['justSignedUp'] as bool? ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── Post-Verification Onboarding (authenticated, no shell) ──────────────
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>?;
          final hasPending =
              ref.read(pendingVerificationProvider).valueOrNull != null;
          return CompleteProfileScreen(
            justVerified: (args?['justVerified'] as bool?) ?? hasPending,
            initialFullName: args?['fullName'] as String?,
          );
        },
      ),

      // ── Owner Dashboard (protected, no shell — full-screen role view) ───────
      GoRoute(
        path: AppRoutes.ownerDashboard,
        name: 'owner-dashboard',
        builder: (context, state) => const OwnerDashboardScreen(),
      ),

      // ── Main App Shell (StatefulShellRoute) ────────────────────────────────
      //
      // Five branches, each with its own navigator stack.
      // The ShellScaffold renders the NavigationBar and the active branch.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // ── Branch 0: Explore / Venues ─────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.venues,
                name: 'venues',
                builder: (context, state) => const VenuesScreen(),
                routes: [
                  GoRoute(
                    path: ':id', // resolves to /venues/:id
                    name: 'venue-detail',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return VenueDetailScreen(venueId: id);
                    },
                  ),
                ],
              ),
              // SlotsScreen is reachable from VenueDetail inside the venues
              // branch so the shell NavigationBar stays visible.
              GoRoute(
                path: AppRoutes.slots,
                name: 'slots',
                builder: (context, state) {
                  final args = state.extra as Map<String, dynamic>?;
                  if (args == null) {
                    return const Scaffold(
                      body: Center(
                        child: Text('Invalid navigation: missing slot data'),
                      ),
                    );
                  }
                  return SlotsScreen(
                    courtId: args['courtId'] as String,
                    courtName: args['courtName'] as String? ?? 'Court',
                    sport: args['sport'] as String? ?? 'Sport',
                    hourlyPrice:
                        (args['hourlyPrice'] as num?)?.toDouble() ?? 0.0,
                  );
                },
              ),
            ],
          ),

          // ── Branch 1: Matches ───────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.matches,
                name: 'matches',
                builder: (context, state) => const MatchesScreen(),
                routes: [
                  // ⚠️ /matches/create MUST be declared before /matches/:matchId
                  GoRoute(
                    path: 'create',
                    name: 'create-match',
                    builder: (context, state) => const CreateMatchScreen(),
                  ),
                  GoRoute(
                    path: ':matchId',
                    name: 'match-detail',
                    builder: (context, state) {
                      final match = state.extra as match_entity.Match?;
                      if (match == null) {
                        return const Scaffold(
                          body: Center(
                            child:
                                Text('Invalid navigation: missing match data'),
                          ),
                        );
                      }
                      return MatchDetailScreen(match: match);
                    },
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 2: Teams ─────────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.teams,
                name: 'teams',
                builder: (context, state) => const TeamsScreen(),
                routes: [
                  // ⚠️ /teams/create MUST be declared before /teams/:teamId
                  GoRoute(
                    path: 'create',
                    name: 'create-team',
                    builder: (context, state) => const CreateTeamScreen(),
                  ),
                  GoRoute(
                    path: ':teamId',
                    name: 'team-detail',
                    builder: (context, state) {
                      final team = state.extra as team_entity.Team?;
                      if (team == null) {
                        return const Scaffold(
                          body: Center(
                            child:
                                Text('Invalid navigation: missing team data'),
                          ),
                        );
                      }
                      return TeamDetailScreen(team: team);
                    },
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 3: Bookings ──────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.bookings,
                name: 'bookings',
                builder: (context, state) => const BookingsScreen(),
                routes: [
                  GoRoute(
                    path: ':bookingId',
                    name: 'booking-detail',
                    builder: (context, state) {
                      final booking = state.extra as booking_entity.Booking?;
                      if (booking == null) {
                        return const Scaffold(
                          body: Center(
                            child: Text(
                                'Invalid navigation: missing booking data'),
                          ),
                        );
                      }
                      return BookingDetailScreen(booking: booking);
                    },
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 4: Profile ───────────────────────────────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: 'edit-profile',
                    builder: (context, state) {
                      final profile = state.extra as Profile?;
                      return EditProfileScreen(initialProfile: profile);
                    },
                  ),
                  GoRoute(
                    path: 'add-sport',
                    name: 'add-sport',
                    builder: (context, state) {
                      final sport = state.extra as UserSport?;
                      return AddSportScreen(initialSport: sport);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    refreshNotifier.dispose();
    router.dispose();
  });

  return router;
});
