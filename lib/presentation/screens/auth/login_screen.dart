import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import 'auth_shared.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthEntryLayout(
      title: 'Welcome back.',
      subtitle: 'Pick up where you left off.',
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 650 || size.width > size.height;

    return AuthFormCard(
      compact: compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SIGN IN',
            style: TextStyle(
              color: AuthColors.blue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.35,
            ),
          ),
          SizedBox(height: compact ? 14 : 18),
          AuthEntrance(
            delay: 120,
            child: const AuthTextField(
              label: 'Email address',
              hint: 'you@example.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
          ),
          SizedBox(height: compact ? 10 : 14),
          AuthEntrance(
            delay: 170,
            child: const AuthTextField(
              label: 'Password',
              hint: 'Enter your password',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Text(
                'Forgot password?',
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: AuthColors.blue),
              ),
            ),
          ),
          const SizedBox(height: 4),
          AuthEntrance(
            delay: 220,
            child: const AuthPrimaryButton(label: 'Sign in'),
          ),
          SizedBox(height: compact ? 12 : 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'New to DayLife?',
                style: TextStyle(color: AuthColors.muted, fontSize: 14),
              ),
              TextButton(
                onPressed: () => context.go(RouteNames.register),
                style: TextButton.styleFrom(foregroundColor: AuthColors.blue),
                child: const Text('Create an account'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'UI preview only. Nothing is saved or sent.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AuthColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
