import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:day_life/app/router/app_router.dart';
import 'package:day_life/app/theme/app_theme.dart';
import 'package:day_life/core/auth/auth_session_controller.dart';

void main() {
  const viewports = [
    Size(360, 567),
    Size(430, 932),
    Size(768, 1024),
    Size(1024, 600),
  ];
  const routes = [
    '/',
    '/home',
    '/timeline',
    '/calendar',
    '/stats',
    '/planner',
    '/settings',
    '/login',
    '/register',
  ];

  for (final route in routes) {
    for (final viewport in viewports) {
      testWidgets('$route fits ${viewport.width}x${viewport.height}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        final authSession = AuthSessionController.forTesting(
          authenticated:
              route != '/' && route != '/login' && route != '/register',
        );
        final router = createAppRouter(
          initialLocation: route,
          authSession: authSession,
        );
        addTearDown(router.dispose);
        addTearDown(authSession.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.darkTheme,
            darkTheme: AppTheme.darkTheme,
          ),
        );
        if (route == '/') {
          await tester.pump(const Duration(seconds: 4));
          await tester.pump(const Duration(milliseconds: 500));
        } else {
          await tester.pump(const Duration(milliseconds: 600));
        }

        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final viewport in viewports) {
    testWidgets(
      'all onboarding slides fit ${viewport.width}x${viewport.height}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        final authSession = AuthSessionController.forTesting();
        final router = createAppRouter(
          initialLocation: '/onboarding',
          authSession: authSession,
        );
        addTearDown(router.dispose);
        addTearDown(authSession.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.darkTheme,
            darkTheme: AppTheme.darkTheme,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Skip'), findsOneWidget);
        for (var slide = 1; slide < 4; slide++) {
          await tester.drag(find.byType(PageView), Offset(-viewport.width, 0));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'after swiping to onboarding slide ${slide + 1}',
          );
        }

        expect(find.text('Get Started'), findsOneWidget);
      },
    );
  }
}
