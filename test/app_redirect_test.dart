import 'package:daylife/app.dart';
import 'package:daylife/screens/auth/login_screen.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/state/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(AuthProvider auth) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ThemeProvider()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProxyProvider<AuthProvider, DataScope>(
          create: (ctx) => DataScope(auth),
          update: (ctx, a, prev) => prev ?? DataScope(a),
        ),
      ],
      child: const DayLifeApp(),
    );

Finder _formField(String label) => find.byWidgetPredicate(
      // TextFormField does not expose `decoration` publicly; the inner
      // TextField (which has an EditableText descendant) does.
      (w) => w is TextField && w.decoration?.labelText == label,
      skipOffstage: false,
    );

void main() {
  setUp(() {
    // Onboarding already completed, nothing pending: start at Login.
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
    });
  });

  testWidgets('unauthenticated users are redirected to /login',
      (tester) async {
    final auth = AuthProvider();
    await auth.init(); // isInitialized must be true for the redirect to fire
    expect(auth.isAuthenticated, isFalse);

    await tester.pumpWidget(_app(auth));
    await tester.pump();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    auth.dispose();
  });

  testWidgets('sign-in in an unconfigured build surfaces a clear hint',
      (tester) async {
    final auth = AuthProvider();
    await auth.init();

    await tester.pumpWidget(_app(auth));
    await tester.pump();

    await tester.enterText(_formField('Email'), 'test@example.com');
    await tester.enterText(_formField('Password'), 'secret1');
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(
      find.text('Firebase is not configured for this build.'),
      findsOneWidget,
    );
    expect(auth.isAuthenticated, isFalse);

    auth.dispose();
  });
}
