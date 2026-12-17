// DayLife — Plan Your Day. Live Your Life.
// Main app entry point with theme, routing, and initialization

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/theme/app_theme.dart';
import 'app/router/app_router.dart';
import 'core/services/onboarding_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  await SharedPreferences.getInstance();

  runApp(const ProviderScope(child: DayLifeApp()));
}

class DayLifeApp extends ConsumerWidget {
  const DayLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'DayLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Dark mode first
      routerConfig: appRouter,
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
  static Future<void> initialize() async {
    // Check onboarding status
    await OnboardingService.isOnboardingCompleted();
    // Future: Initialize other services (notifications, alarms, etc.)
    // Future: Setup Firebase if needed
  }
}