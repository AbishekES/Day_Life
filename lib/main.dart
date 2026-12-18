// DayLife — Plan Your Day. Live Your Life.
// Main app entry point with theme, routing, and initialization

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/theme/app_theme.dart';
import 'app/router/app_router.dart';
import 'app/constants/route_names.dart';
import 'core/services/onboarding_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final onboardingCompleted = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      child: DayLifeApp(
        initialLocation:
            onboardingCompleted ? RouteNames.login : RouteNames.splash,
      ),
    ),
  );
}

class DayLifeApp extends ConsumerWidget {
  const DayLifeApp({
    super.key,
    this.initialLocation = RouteNames.splash,
  });

  final String initialLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = createAppRouter(initialLocation: initialLocation);

    return MaterialApp.router(
      title: 'DayLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Dark mode first
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child!,
        );
      },
    );
  }
}

/// App initialization wrapper for future use
class AppInitializer {
  static Future<bool> initialize() async {
    await SharedPreferences.getInstance();
    return OnboardingService.isOnboardingCompleted();
  }
}