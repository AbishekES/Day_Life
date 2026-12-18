import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';
import 'auth_entry_layout.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 650 || size.width > size.height;

    return AuthEntryLayout(
      title: 'Create your account.',
      subtitle: 'A little more structure for the days ahead.',
      form: AuthFormCard(
        compact: compact,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PlannerEyebrow('GET STARTED'),
            SizedBox(height: compact ? 14 : 18),
            PlannerEntrance(
              delay: 90,
              child: const AuthTextField(
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.person_outline_rounded,
              ),
            ),
            SizedBox(height: compact ? 9 : 12),
            PlannerEntrance(
              delay: 130,
              child: const AuthTextField(
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            SizedBox(height: compact ? 9 : 12),
            PlannerEntrance(
              delay: 170,
              child: const AuthTextField(
                label: 'Password',
                hint: 'Create a password',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
            ),
            SizedBox(height: compact ? 12 : 16),
            PlannerEntrance(
              delay: 210,
              child: const AuthPrimaryButton(label: 'Create account'),
            ),
            SizedBox(height: compact ? 8 : 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Already have an account?',
                  style: TextStyle(color: PlannerColors.muted, fontSize: 14),
                ),
                TextButton(
                  onPressed: () => context.go(RouteNames.login),
                  child: const Text('Sign in'),
                ),
              ],
            ),
            const Text(
              'UI preview only. Nothing is saved or sent.',
              textAlign: TextAlign.center,
              style: TextStyle(color: PlannerColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
