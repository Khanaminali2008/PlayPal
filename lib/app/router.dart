import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/bookings/presentation/screens/bookings_screen.dart';
import '../features/matches/presentation/screens/matches_screen.dart';
import '../features/owner_dashboard/presentation/screens/owner_dashboard_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/teams/presentation/screens/teams_screen.dart';
import '../features/venues/presentation/screens/venues_screen.dart';
import 'routes.dart';

/// The application's GoRouter instance.
///
/// All route paths are defined in [AppRoutes].
/// Auth guards and redirects will be added in the auth prompt.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  debugLogDiagnostics: true,
  routes: [
    // ── Auth ────────────────────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      name: 'signup',
      builder: (context, state) => const SignupScreen(),
    ),

    // ── Profile ─────────────────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.profile,
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
    ),

    // ── Main Features ────────────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.venues,
      name: 'venues',
      builder: (context, state) => const VenuesScreen(),
    ),
    GoRoute(
      path: AppRoutes.bookings,
      name: 'bookings',
      builder: (context, state) => const BookingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.matches,
      name: 'matches',
      builder: (context, state) => const MatchesScreen(),
    ),
    GoRoute(
      path: AppRoutes.teams,
      name: 'teams',
      builder: (context, state) => const TeamsScreen(),
    ),

    // ── Owner ────────────────────────────────────────────────────────────────
    GoRoute(
      path: AppRoutes.ownerDashboard,
      name: 'owner-dashboard',
      builder: (context, state) => const OwnerDashboardScreen(),
    ),
  ],
);
