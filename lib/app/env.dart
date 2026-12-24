import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'constants.dart';

class Env {
  /// Loads the environment file `.env`
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  /// Get the Supabase endpoint URL
  static String get supabaseUrl {
    final url = dotenv.env['SUPABASE_URL'];
    if (url == null || url.isEmpty) {
      throw Exception('SUPABASE_URL environment variable is missing.');
    }
    return url;
  }

  /// Get the Supabase Anonymous API key
  static String get supabaseAnonKey {
    final key = dotenv.env['SUPABASE_ANON_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('SUPABASE_ANON_KEY environment variable is missing.');
    }
    return key;
  }

  /// Deep-link redirect URL used for Supabase Auth callbacks
  /// (email verification & password recovery).
  ///
  /// Defaults to [AppConstants.authRedirectUrl] (`playpal://auth-callback`)
  /// and can be overridden via `AUTH_REDIRECT_URL` in `.env`.
  static String get authRedirectUrl {
    final custom = dotenv.env['AUTH_REDIRECT_URL']?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    return AppConstants.authRedirectUrl;
  }

  /// Get the application run mode
  static String get appEnv {
    return dotenv.env['APP_ENV'] ?? 'development';
  }

  /// Get debug mode flag
  static bool get debugMode {
    return (dotenv.env['DEBUG_MODE'] ?? 'false').toLowerCase() == 'true';
  }
}
