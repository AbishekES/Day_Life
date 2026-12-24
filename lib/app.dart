import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/settings_repository.dart';
import 'i18n/app_localizations.dart';
import 'screens/alarm/alarm_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/calendar/calendar_screen.dart';
import 'screens/calendar/event_editor_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/main/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/planner/planner_screen.dart';
import 'screens/planner/routine_editor_screen.dart';
import 'screens/planner/task_editor_screen.dart';
import 'screens/reminders/reminder_center.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'screens/timeline/timeline_screen.dart';
import 'state/auth_provider.dart';
import 'state/data_scope.dart';
import 'state/theme_provider.dart';
import 'theme/app_theme.dart';
import 'theme/daylife_colors.dart';
import 'utils/date_utils.dart';

class DayLifeApp extends StatelessWidget {
  const DayLifeApp({super.key});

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
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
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
    final isAuthRoute = loc == '/login' || loc == '/register';
    final isOnboarding = loc == '/onboarding';

    if (!auth.isInitialized) return null;

    if (!auth.isAuthenticated && !auth.isGuest) {
      if (!isAuthRoute) return '/login';
    } else if (isAuthRoute) {
      return '/';
    }
    return null;
  },
);
