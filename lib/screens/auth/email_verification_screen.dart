import 'package:daylife/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';
import '../../widgets/auth_scaffold.dart';

/// Dedicated pending-verification step shown after registration (and when an
/// unconfirmed account tries to sign in). It shows the registered email, asks
/// the user to click the verification link Firebase sent, and offers a resend
/// action with a cooldown. Tapping "I've verified" reloads the user from
/// Firebase Auth and checks [AuthUser.emailVerified].
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

enum _Action { verify, resend }

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  _Action? _inFlight;
  String? _error;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _verify() async {
    if (_inFlight != null) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    setState(() {
      _inFlight = _Action.verify;
      _error = null;
    });
    final error = await auth.verifyEmail();
    if (!mounted) return;
    setState(() {
      _inFlight = null;
      _error = error;
    });
    if (error == null && auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email verified. Welcome to DayLife!')),
      );
      context.go('/');
    }
  }

  Future<void> _resend() async {
    if (_inFlight != null) return;
    final auth = context.read<AuthProvider>();
    setState(() {
      _inFlight = _Action.resend;
      _error = null;
    });
    final error = await auth.resendVerificationEmail();
    if (!mounted) return;
    setState(() {
      _inFlight = null;
      _error = error;
    });
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'A new verification email was sent to '
            '${auth.pendingEmail ?? 'your email'}.',
          ),
        ),
      );
    }
  }

  void _useDifferentEmail() {
    context.read<AuthProvider>().clearPendingVerification();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final email = auth.pendingEmail ?? '';
    final cooldown = auth.resendCooldownRemaining;
    final busy = _inFlight != null;
    final verifying = _inFlight == _Action.verify;
    final resending = _inFlight == _Action.resend;

    return AuthScaffold(
      title: 'Verify your email',
      subtitle: 'Your account is pending until we confirm this email address.',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Check your inbox', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Firebase sent a verification link to',
            textAlign: TextAlign.center,
            style:
                theme.textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            key: const Key('pending_email'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: c.primary,
            ),
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Container(
              key: const Key('verification_error'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 18, color: c.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: c.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.icon(
            key: const Key('verify_email_button'),
            onPressed: busy ? null : _verify,
            icon: verifying
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.verified_outlined),
            label: Text(verifying ? 'Checking…' : "I've verified"),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const Key('resend_email_button'),
            onPressed: busy || cooldown > 0 ? null : _resend,
            icon: resending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              resending
                  ? 'Sending again…'
                  : cooldown > 0
                      ? 'Resend in ${cooldown}s'
                      : 'Resend verification email',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Didn't get the email? Check your spam folder or resend it.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          TextButton(
            key: const Key('back_to_sign_in_button'),
            onPressed: busy ? null : _useDifferentEmail,
            child: const Text('Use a different email / Back to sign in'),
          ),
        ],
      ),
    );
  }
}
