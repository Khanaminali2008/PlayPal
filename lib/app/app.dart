import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

/// Root application widget.
///
/// Wrapped in [ProviderScope] by [main.dart].
/// Uses [MaterialApp.router] with GoRouter for navigation
/// and the custom [AppTheme] for Material 3 styling.
class PlayPalApp extends ConsumerWidget {
  const PlayPalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'PlayPal',
      debugShowCheckedModeBanner: false,

      // Material 3 theming
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      // GoRouter
      routerConfig: router,
    );
  }
}
