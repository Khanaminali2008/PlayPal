/// Defines all route path constants for the application.
/// Navigation always uses these constants — never inline strings.
abstract final class AppRoutes {
  // Auth
  static const String login = '/login';
  static const String signup = '/signup';

  // Main App
  static const String venues = '/venues';
  static const String bookings = '/bookings';
  static const String matches = '/matches';
  static const String teams = '/teams';

  // Profile
  static const String profile = '/profile';

  // Owner
  static const String ownerDashboard = '/owner-dashboard';
}
