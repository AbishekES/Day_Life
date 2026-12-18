import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import 'auth_shared.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthEntryLayout(
      title: 'Create your account.',
      subtitle: 'A little more structure for the days ahead.',
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 650 || size.width > size.height;
    final spacing = compact ? 9.0 : 13.0;

    return AuthFormCard(
      compact: compact,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'CREATE ACCOUNT',
            style: TextStyle(
              color: AuthColors.blue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.35,
            ),
          ),
          SizedBox(height: compact ? 14 : 18),
          AuthEntrance(
            delay: 100,
            child: const AuthTextField(
              label: 'Full name',
              hint: 'Your name',
              icon: Icons.person_outline_rounded,
            ),
          ),
          SizedBox(height: spacing),
          AuthEntrance(
            delay: 145,
            child: const AuthTextField(
              label: 'Email address',
              hint: 'you@example.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
          ),
          SizedBox(height: spacing),
          AuthEntrance(
            delay: 190,
            child: const AuthTextField(
              label: 'Password',
              hint: 'Create a password',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
          ),
          SizedBox(height: spacing),
          AuthEntrance(
            delay: 235,
            child: const AuthTextField(
              label: 'Confirm password',
              hint: 'Enter your password again',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
          ),
          SizedBox(height: compact ? 14 : 18),
          AuthEntrance(
            delay: 280,
            child: const AuthPrimaryButton(label: 'Create account'),
          ),
          SizedBox(height: compact ? 10 : 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Already have an account?',
                style: TextStyle(color: AuthColors.muted, fontSize: 14),
              ),
              TextButton(
                onPressed: () => context.go(RouteNames.login),
                style: TextButton.styleFrom(foregroundColor: AuthColors.blue),
                child: const Text('Sign in'),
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
