import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../state/auth_provider.dart';

/// "Continue with Google / Apple" buttons shared by the Login and Register
/// screens. Both providers create an account on first use and sign in on
/// subsequent uses, so the same pair is shown on both screens.
class SocialAuthButtons extends StatefulWidget {
  const SocialAuthButtons({super.key});

  @override
  State<SocialAuthButtons> createState() => _SocialAuthButtonsState();
}

class _SocialAuthButtonsState extends State<SocialAuthButtons> {
  String? _pending;

  Future<void> _run(
    String id,
    String label,
    Future<String?> Function(AuthProvider auth) action,
  ) async {
    if (_pending != null) return;
    setState(() => _pending = id);
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    String? error;
    try {
      error = await action(auth);
    } finally {
      if (mounted) {
        setState(() => _pending = null);
      }
    }
    if (!mounted) return;
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else if (auth.isAuthenticated) {
      context.go('/');
    } else if (auth.oauthSignInPending) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Continue $label sign-in in your browser, then return to DayLife.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final busy = auth.isBusy || _pending != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or continue with',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('google_sign_in_button'),
          onPressed: busy
              ? null
              : () => _run(
                    'google',
                    'Google',
                    (auth) => auth.signInWithGoogle(),
                  ),
          icon: _pending == 'google'
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF1F1F1F),
                  ),
                )
              : const Icon(Icons.g_mobiledata, size: 28, color: Color(0xFF4285F4)),
          label: const Text('Continue with Google'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF1F1F1F),
            disabledBackgroundColor: Colors.white70,
            disabledForegroundColor: const Color(0xFF1F1F1F),
            side: const BorderSide(color: Color(0xFFDADCE0)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('apple_sign_in_button'),
          onPressed: busy
              ? null
              : () => _run(
                    'apple',
                    'Apple',
                    (auth) => auth.signInWithApple(),
                  ),
          icon: _pending == 'apple'
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.apple, size: 22),
          label: const Text('Continue with Apple'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.black87,
            disabledForegroundColor: Colors.white70,
            side: const BorderSide(color: Colors.white24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
