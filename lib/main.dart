// DayLife — Plan Your Day. Live Your Life.
// Main app entry point with theme, routing, and initialization

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme/app_theme.dart';
import 'app/router/app_router.dart';
import 'app/constants/route_names.dart';
import 'core/services/onboarding_service.dart';
import 'core/auth/auth_session_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authSession = AuthSessionController();
  await authSession.initialize();
  final onboardingCompleted = await AppInitializer.initialize();

  runApp(
    ProviderScope(
      child: DayLifeApp(
        authSession: authSession,
        initialLocation: onboardingCompleted
            ? RouteNames.login
            : RouteNames.splash,
      ),
    ),
  );
}

class DayLifeApp extends StatefulWidget {
  const DayLifeApp({
    super.key,
    this.initialLocation = RouteNames.splash,
    this.authSession,
  });

  final String initialLocation;
  final AuthSessionController? authSession;

  @override
  State<DayLifeApp> createState() => _DayLifeAppState();
}

class _DayLifeAppState extends State<DayLifeApp> {
  late final AuthSessionController _authSession;
  late final GoRouter _router;
  late final bool _ownsAuthSession;

  @override
  void initState() {
    super.initState();
    _ownsAuthSession = widget.authSession == null;
    _authSession = widget.authSession ?? AuthSessionController();
    if (!_authSession.isInitialized) {
      _authSession.initialize();
    }
    _router = createAppRouter(
      initialLocation: widget.initialLocation,
      authSession: _authSession,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsAuthSession) _authSession.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DayLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Dark mode first
      routerConfig: _router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.0)),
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
