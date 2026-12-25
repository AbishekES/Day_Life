import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'i18n/app_localizations.dart';
import 'screens/alarm/alarm_screen.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/calendar/event_editor_screen.dart';
import 'screens/main/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/planner/routine_editor_screen.dart';
import 'screens/planner/task_editor_screen.dart';
import 'screens/reminders/reminder_center.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'state/auth_provider.dart';
import 'state/theme_provider.dart';
import 'theme/app_theme.dart';

class DayLifeApp extends StatefulWidget {
  const DayLifeApp({super.key});

  @override
  State<DayLifeApp> createState() => _DayLifeAppState();
}

class _DayLifeAppState extends State<DayLifeApp> {
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refreshing on auth changes lets browser-OAuth deep-link callbacks
    // (e.g. Apple on Android) navigate away from Login automatically.
    _router ??= _buildRouter(refreshListenable: context.read<AuthProvider>());
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return MaterialApp.router(
      title: 'DayLife',
      debugShowCheckedModeBanner: false,
      themeMode: theme.mode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates(),
      routerConfig: _router!,
    );
  }
}

GoRouter _buildRouter({Listenable? refreshListenable}) => GoRouter(
  initialLocation: '/',
  refreshListenable: refreshListenable,
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) => const EmailVerificationScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    // The main shell (with DataGate + alarm overlay).
    GoRoute(
      path: '/',
      builder: (context, state) => DataGate(
        child: AlarmGate(child: const MainShell()),
      ),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/reminders',
      builder: (context, state) => const ReminderCenterScreen(),
    ),
    GoRoute(
      path: '/task/new',
      builder: (context, state) => const TaskEditorScreen(),
    ),
    GoRoute(
      path: '/task/:id',
      builder: (context, state) => TaskEditorScreen(
        taskId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/routine/new',
      builder: (context, state) => const RoutineEditorScreen(),
    ),
    GoRoute(
      path: '/routine/:id',
      builder: (context, state) => RoutineEditorScreen(
        routineId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/event/new',
      builder: (context, state) => const EventEditorScreen(),
    ),
    GoRoute(
      path: '/event/:id',
      builder: (context, state) => EventEditorScreen(
        eventId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final loc = state.matchedLocation;

    // 1. Still restoring session / preferences → branded splash screen.
    if (loc == '/splash') return null;
    if (!auth.isInitialized) return '/splash';

    // 2. First launch → the 4-page onboarding, before any auth screen.
    if (!auth.onboardingCompleted) {
      return loc == '/onboarding' ? null : '/onboarding';
    }

    // 3. Authenticated (verified) users bypass the entry/auth screens.
    final isAuthRoute = loc == '/login' || loc == '/register';
    if (auth.isAuthenticated) {
      return (isAuthRoute || loc == '/verify-email') ? '/' : null;
    }

    // 4. Account gate: onboarding done → login unless signed in.
    if (loc == '/onboarding') return null; // replay from Settings

    // An email awaiting OTP verification stays on (or returns to) the
    // verification screen instead of bouncing to Login unexplained.
    if (auth.requiresEmailVerification) {
      return loc == '/verify-email' ? null : '/verify-email';
    }
    if (loc == '/verify-email') return '/login';
    if (!isAuthRoute) return '/login';
    return null;
  },
);
