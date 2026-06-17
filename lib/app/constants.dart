class AppConstants {
  static const String appName = 'PlayPal';

  // UI Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // Border Radius
  static const double borderRadiusSm = 8.0;
  static const double borderRadiusMd = 12.0;
  static const double borderRadiusLg = 16.0;
  static const double borderRadiusXl = 24.0;

  // Local Storage Keys
  static const String secureTokenKey = 'secure_auth_token';
  static const String themeModeKey = 'app_theme_mode';
  static const String cachedProfileKey = 'cached_user_profile';

  // Timeouts
  static const Duration networkTimeout = Duration(seconds: 15);
}
