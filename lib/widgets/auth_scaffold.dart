import 'package:daylife/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';

/// Shared chrome (logo, title, guest-mode card) for the auth screens.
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

/// Card that always offers guest mode (works in offline builds).
class GuestModeCard extends StatelessWidget {
  const GuestModeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final auth = context.read<AuthProvider>();
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(AppTheme.pageMargin),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.cornerLg),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_off, color: c.tertiary, size: 22),
              const SizedBox(width: 8),
              Text('Guest Mode', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            auth.cloudEnabled
                ? 'Start planning offline on this device. You can link an account later without losing tasks.'
                : 'Cloud sync is not configured for this build. Start planning locally — everything is stored in private SQLite on this device.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              auth.enterGuestMode();
              context.go('/');
            },
            icon: const Icon(Icons.person_outline),
            label: const Text('Continue as Guest'),
          ),
        ],
      ),
    );
  }
}
