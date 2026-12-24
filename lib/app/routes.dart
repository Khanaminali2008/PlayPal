/// Defines all route path constants used throughout the application.
///
/// Navigation always references these constants — never inline strings.
/// GoRouter's [redirect] and [initialLocation] also use these values.
abstract final class AppRoutes {
  // ── Splash ────────────────────────────────────────────────────────────────
  /// Root path shown while [authStateProvider] is resolving the persisted
  /// session. The GoRouter redirect moves away from here once auth is known.
  static const String splash = '/';

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String signup = '/signup';
  static const String verifyEmail = '/verify-email';
  static const String authCallback = '/auth-callback';
  static const String onboarding = '/onboarding';
  static const String forgotPassword = '/forgot-password';

  // ── Main App ──────────────────────────────────────────────────────────────
  static const String venues = '/venues';
  static const String venueDetail = '/venues/:id';
  static const String bookings = '/bookings';
  static const String bookingDetail = '/bookings/:bookingId';
  static const String slots = '/bookings/slots';
  static const String matches = '/matches';
  static const String createMatch = '/matches/create';
  static const String matchDetail = '/matches/:matchId';
  static const String teams = '/teams';
  static const String createTeam = '/teams/create';
  static const String teamDetail = '/teams/:teamId';

  // ── Profile ───────────────────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String addSport = '/profile/add-sport';

  // ── Owner ─────────────────────────────────────────────────────────────────
  static const String ownerDashboard = '/owner-dashboard';
}
