import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';
import 'auth_entry_layout.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 650 || size.width > size.height;

    return AuthEntryLayout(
      title: 'Welcome back.',
      subtitle: 'Pick up where you left off.',
      form: AuthFormCard(
        compact: compact,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PlannerEyebrow('SIGN IN'),
            SizedBox(height: compact ? 14 : 18),
            PlannerEntrance(
              delay: 110,
              child: const AuthTextField(
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            SizedBox(height: compact ? 10 : 14),
            PlannerEntrance(
              delay: 155,
              child: const AuthTextField(
                label: 'Password',
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
            ),
            const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Text(
                  'Forgot password?',
                  style: TextStyle(
                    color: PlannerColors.blue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            PlannerEntrance(
              delay: 200,
              child: const AuthPrimaryButton(label: 'Sign in'),
            ),
            SizedBox(height: compact ? 10 : 14),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'New to DayLife?',
                  style: TextStyle(color: PlannerColors.muted, fontSize: 14),
                ),
                TextButton(
                  onPressed: () => context.go(RouteNames.register),
                  child: const Text('Create an account'),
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
