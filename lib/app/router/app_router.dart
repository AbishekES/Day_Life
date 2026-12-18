// DayLife App Router
// GoRouter configuration for all screens

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_names.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';

/// App router configuration
GoRouter createAppRouter({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  debugLogDiagnostics: true,
  routes: [
    // Splash Screen
    GoRoute(
      path: RouteNames.splash,
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),

    // Onboarding
    GoRoute(
      path: RouteNames.onboarding,
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Placeholder routes for future screens
    GoRoute(
      path: RouteNames.login,
      name: 'login',
      builder: (context, state) => _PlaceholderScreen(title: 'Login Screen'),
    ),
    GoRoute(
      path: RouteNames.register,
      name: 'register',
      builder: (context, state) => _PlaceholderScreen(title: 'Register Screen'),
    ),
    GoRoute(
      path: RouteNames.home,
      name: 'home',
      builder: (context, state) => _PlaceholderScreen(title: 'Home Dashboard'),
    ),
    GoRoute(
      path: RouteNames.timeline,
      name: 'timeline',
      builder: (context, state) => _PlaceholderScreen(title: 'Daily Schedule'),
    ),
    GoRoute(
      path: RouteNames.calendar,
      name: 'calendar',
      builder: (context, state) => _PlaceholderScreen(title: 'Calendar'),
    ),
    GoRoute(
      path: RouteNames.stats,
      name: 'stats',
      builder: (context, state) => _PlaceholderScreen(title: 'Statistics'),
    ),
  ],
  errorBuilder: (context, state) => _PlaceholderScreen(
    title: 'Page Not Found',
    subtitle: 'Route: ${state.uri}',
  ),
);

/// Simple placeholder screen for unimplemented routes
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction_outlined,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}