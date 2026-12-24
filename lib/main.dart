import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/supabase_config.dart';
import 'state/auth_provider.dart';
import 'state/data_scope.dart';
import 'state/theme_provider.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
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
