import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/env.dart';

/// Service responsible for initializing Supabase and its environment configuration.
class SupabaseService {
  /// Initializes the environment configuration and the Supabase client.
  static Future<void> initialize() async {
    try {
      // 1. Initialize environment variables from the .env file
      await Env.init();
      debugPrint('Environment configuration loaded successfully.');

      // 2. Initialize the Supabase client with PKCE auth deep-link support
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          autoRefreshToken: true,
          detectSessionInUri: true,
        ),
      );
      debugPrint('Supabase client initialized successfully.');
    } catch (e, stackTrace) {
      debugPrint('Error during Supabase initialization: $e');
      debugPrint('Stack trace: $stackTrace');
      // Propagate the error so that the application fails to start if initialization fails
      rethrow;
    }
  }
}
