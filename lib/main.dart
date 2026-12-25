import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'state/auth_provider.dart';
import 'state/data_scope.dart';
import 'state/theme_provider.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase not configured yet — show a clear setup error instead of crashing.
    debugPrint('Firebase initialization failed: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProxyProvider<AuthProvider, DataScope>(
          create: (ctx) => DataScope(ctx.read<AuthProvider>()),
          update: (ctx, auth, prev) => prev ?? DataScope(auth),
        ),
      ],
      child: const DayLifeApp(),
    ),
  );
}
