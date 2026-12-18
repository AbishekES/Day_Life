// DayLife App Router
// GoRouter configuration for all screens

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_names.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';

/// App router configuration
GoRouter createAppRouter({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  debugLogDiagnostics: true,
  routes: [
    // Splash Screen
    GoRoute(
      path: RouteNames.splash,
      name: 'splash',
      pageBuilder: (context, state) => _splashTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const SplashScreen(),
      ),
    ),

    // Onboarding
    GoRoute(
      path: RouteNames.onboarding,
      name: 'onboarding',
      pageBuilder: (context, state) => _slideUpTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const OnboardingScreen(),
      ),
    ),

    // Placeholder routes for future screens
    GoRoute(
      path: RouteNames.login,
      name: 'login',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const LoginScreen(),
      ),
    ),
    GoRoute(
      path: RouteNames.register,
      name: 'register',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const RegisterScreen(),
      ),
    ),
    GoRoute(
      path: RouteNames.home,
      name: 'home',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const _PlaceholderScreen(title: 'Home Dashboard'),
      ),
    ),
    GoRoute(
      path: RouteNames.timeline,
      name: 'timeline',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const _PlaceholderScreen(title: 'Daily Schedule'),
      ),
    ),
    GoRoute(
      path: RouteNames.calendar,
      name: 'calendar',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const _PlaceholderScreen(title: 'Calendar'),
      ),
    ),
    GoRoute(
      path: RouteNames.stats,
      name: 'stats',
      pageBuilder: (context, state) => _fadeSlideTransitionPage(
        context: context,
        pageKey: state.pageKey,
        child: const _PlaceholderScreen(title: 'Statistics'),
      ),
    ),
  ],
  errorBuilder: (context, state) => _PlaceholderScreen(
    title: 'Page Not Found',
    subtitle: 'Route: ${state.uri}',
  ),
);

CustomTransitionPage<void> _splashTransitionPage({
  required BuildContext context,
  required LocalKey pageKey,
  required Widget child,
}) {
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  final duration = disableAnimations
      ? Duration.zero
      : const Duration(milliseconds: 360);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;

      final slideAnimation =
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(-1.0, 0.0),
          ).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeInOutCubic,
            ),
          );
      return SlideTransition(position: slideAnimation, child: child);
    },
  );
}

CustomTransitionPage<void> _slideUpTransitionPage({
  required BuildContext context,
  required LocalKey pageKey,
  required Widget child,
}) {
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  final duration = disableAnimations
      ? Duration.zero
      : const Duration(milliseconds: 360);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;

      final slideAnimation = Tween<Offset>(
        begin: const Offset(0.0, 1.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: slideAnimation, child: child);
    },
  );
}

CustomTransitionPage<void> _fadeSlideTransitionPage({
  required BuildContext context,
  required LocalKey pageKey,
  required Widget child,
}) {
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  final duration = disableAnimations
      ? Duration.zero
      : const Duration(milliseconds: 300);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;

      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final slideAnimation = Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).animate(curvedAnimation);

      return FadeTransition(
        opacity: curvedAnimation,
        child: SlideTransition(position: slideAnimation, child: child),
      );
    },
  );
}

/// Simple placeholder screen for unimplemented routes
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, this.subtitle});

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
