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

      // 2. Initialize the Supabase client
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabaseAnonKey,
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
