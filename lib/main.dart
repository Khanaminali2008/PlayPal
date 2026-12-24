import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/env.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file
  await Env.init();

  // Initialize Supabase using credentials from .env with PKCE deep-link
  // handling enabled so email verification callbacks restore sessions cleanly.
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
      autoRefreshToken: true,
      detectSessionInUri: true,
    ),
  );

  runApp(
    // ProviderScope is required by flutter_riverpod
    const ProviderScope(
      child: PlayPalApp(),
    ),
  );
}