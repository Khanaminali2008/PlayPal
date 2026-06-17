import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

/// Application entry point.
///
/// Responsibilities at this stage:
/// - Ensure Flutter bindings are initialized.
/// - Wrap the app in [ProviderScope] for Riverpod.
///
/// Supabase initialization will be added in the auth prompt.
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: PlayPalApp(),
    ),
  );
}
