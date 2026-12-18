// DayLife App Router
// GoRouter configuration for the app shell and secondary screens.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_session_controller.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/calendar/calendar_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/planner/planner_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/statistics/stats_screen.dart';
import '../../presentation/screens/timeline/timeline_screen.dart';
import '../../presentation/widgets/planner/planner_ui.dart';
import '../constants/route_names.dart';

GoRouter createAppRouter({
  required String initialLocation,
  AuthSessionController? authSession,
}) {
  final session = authSession ?? AuthSessionController.forTesting();
  return GoRouter(
    initialLocation: initialLocation,
    debugLogDiagnostics: true,
    refreshListenable: session,
    redirect: (context, state) {
      final path = state.uri.path;
      final protected = _protectedRoutes.contains(path);
      if (protected && !session.hasAccess) {
        return Uri(
          path: RouteNames.login,
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }

      if (session.hasAccess &&
          (path == RouteNames.login || path == RouteNames.register)) {
        final destination = state.uri.queryParameters['from'];
        final destinationUri = destination == null
            ? null
            : Uri.tryParse(destination);
        if (destinationUri != null &&
            _protectedRoutes.contains(destinationUri.path)) {
          return destination;
        }
        return RouteNames.home;
      }
      if (path == RouteNames.splash && session.hasAccess) {
        return RouteNames.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: 'splash',
        pageBuilder: (context, state) =>
            _splashPage(context, state.pageKey, const SplashScreen()),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) =>
            _onboardingPage(context, state.pageKey, const OnboardingScreen()),
      ),
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        pageBuilder: (context, state) => _mainScreenPage(
          context,
          state.pageKey,
          LoginScreen(authSession: session),
        ),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        pageBuilder: (context, state) => _mainScreenPage(
          context,
          state.pageKey,
          RegisterScreen(authSession: session),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            PlannerAppShell(currentRoute: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            name: 'home',
            pageBuilder: (context, state) =>
                _mainScreenPage(context, state.pageKey, const HomeScreen()),
          ),
          GoRoute(
            path: RouteNames.timeline,
            name: 'timeline',
            pageBuilder: (context, state) =>
                _mainScreenPage(context, state.pageKey, const TimelineScreen()),
          ),
          GoRoute(
            path: RouteNames.calendar,
            name: 'calendar',
            pageBuilder: (context, state) =>
                _mainScreenPage(context, state.pageKey, const CalendarScreen()),
          ),
          GoRoute(
            path: RouteNames.stats,
            name: 'stats',
            pageBuilder: (context, state) =>
                _mainScreenPage(context, state.pageKey, const StatsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.planner,
        name: 'planner',
        pageBuilder: (context, state) =>
            _mainScreenPage(context, state.pageKey, const PlannerScreen()),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: 'settings',
        pageBuilder: (context, state) => _mainScreenPage(
          context,
          state.pageKey,
          SettingsScreen(authSession: session),
        ),
      ),
    ],
    errorBuilder: (context, state) => _NotFoundScreen(path: state.uri.path),
  );
}

const _protectedRoutes = {
  RouteNames.home,
  RouteNames.timeline,
  RouteNames.calendar,
  RouteNames.stats,
  RouteNames.planner,
  RouteNames.settings,
};

CustomTransitionPage<void> _splashPage(
  BuildContext context,
  LocalKey pageKey,
  Widget child,
) {
  final disabled = MediaQuery.disableAnimationsOf(context);
  final duration = disabled ? Duration.zero : const Duration(milliseconds: 360);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final outgoing =
          Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0)).animate(
            CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeInOutCubic,
            ),
          );
      return SlideTransition(position: outgoing, child: child);
    },
  );
}

CustomTransitionPage<void> _onboardingPage(
  BuildContext context,
  LocalKey pageKey,
  Widget child,
) {
  final disabled = MediaQuery.disableAnimationsOf(context);
  final duration = disabled ? Duration.zero : const Duration(milliseconds: 360);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final incoming = Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: incoming, child: child);
    },
  );
}

CustomTransitionPage<void> _mainScreenPage(
  BuildContext context,
  LocalKey pageKey,
  Widget child,
) {
  final disabled = MediaQuery.disableAnimationsOf(context);
  final duration = disabled ? Duration.zero : const Duration(milliseconds: 280);

  return CustomTransitionPage<void>(
    key: pageKey,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final offset = Tween<Offset>(
        begin: const Offset(0, .035),
        end: Offset.zero,
      ).animate(curved);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(position: offset, child: child),
      );
    },
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlannerColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.explore_off_outlined,
                  size: 44,
                  color: PlannerColors.blue,
                ),
                const SizedBox(height: 16),
                const Text(
                  'This page isn’t on today’s plan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: PlannerColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(path, style: const TextStyle(color: PlannerColors.muted)),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => context.go(RouteNames.home),
                  child: const Text('Go to DayLife'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
