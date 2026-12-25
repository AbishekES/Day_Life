import 'package:daylife/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';

/// Shared chrome (logo, title) for the auth screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.showBack = false,
    this.backRoute = '/login',
  });

  final String title;
  final String subtitle;
  final Widget body;
  final bool showBack;
  final String backRoute;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          children: [
            if (showBack)
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.go(backRoute),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              )
            else
              const SizedBox(height: 24),
            const Center(
              child: CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xFF22D3EE),
                child: Icon(Icons.calendar_month, size: 34, color: Color(0xFF00363E)),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: c.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 24),
            body,
          ],
        ),
      ),
    );
  }
}

