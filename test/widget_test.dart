import 'package:daylife/app.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/state/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProxyProvider<AuthProvider, DataScope>(
            create: (ctx) => DataScope(ctx.read<AuthProvider>()),
            update: (ctx, auth, prev) => prev ?? DataScope(auth),
          ),
        ],
        child: const DayLifeApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}