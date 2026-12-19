import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../../core/auth/auth_session_controller.dart';
import '../../widgets/planner/planner_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.authSession});

  final AuthSessionController authSession;

  Future<void> _signOut(BuildContext context) async {
    try {
      await authSession.signOut();
      if (context.mounted) context.go(RouteNames.login);
    } on FirebaseAuthException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message ?? 'Could not sign out.')),
        );
      }
    }
  }

  Future<void> _resendVerification(BuildContext context) async {
    try {
      await authSession.sendEmailVerification();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification email sent.')),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.message ?? 'Could not send verification email.',
            ),
          ),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PlannerSecondaryShell(
      title: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlannerEntrance(
            child: PlannerCard(
              padding: 20,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0xff1d3d58),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: PlannerColors.blue,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authSession.isGuestSession
                              ? 'Guest preview'
                              : authSession.currentUser?.displayName ??
                                    'Your DayLife',
                          style: TextStyle(
                            color: PlannerColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          authSession.isGuestSession
                              ? 'Local UI inspection session'
                              : authSession.currentUser?.email ??
                                    'Personal planner',
                          style: TextStyle(
                            color: PlannerColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: PlannerColors.muted),
                ],
              ),
            ),
          ),
          if (authSession.currentUser?.emailVerified == false) ...[
            const SizedBox(height: 12),
            PlannerEntrance(
              delay: 25,
              child: PlannerPress(
                child: OutlinedButton.icon(
                  onPressed: () => _resendVerification(context),
                  icon: const Icon(Icons.mark_email_unread_outlined),
                  label: const Text('Resend verification email'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PlannerColors.blue,
                    side: const BorderSide(color: PlannerColors.line),
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          PlannerEntrance(
            delay: 35,
            child: PlannerPress(
              child: OutlinedButton.icon(
                onPressed: () => _signOut(context),
                icon: Icon(
                  authSession.isGuestSession
                      ? Icons.logout_rounded
                      : Icons.person_off_outlined,
                ),
                label: Text(
                  authSession.isGuestSession ? 'Exit Guest Mode' : 'Sign out',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: PlannerColors.pink,
                  side: BorderSide(
                    color: PlannerColors.pink.withValues(alpha: .4),
                  ),
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 50,
            child: PlannerSectionHeader(title: 'Appearance'),
          ),
          const SizedBox(height: 10),
          const PlannerEntrance(
            delay: 80,
            child: PlannerCard(
              padding: 6,
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.dark_mode_outlined,
                    title: 'Theme',
                    value: 'Dark',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.translate_rounded,
                    title: 'Language',
                    value: 'English',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 120,
            child: PlannerSectionHeader(title: 'Your day'),
          ),
          const SizedBox(height: 10),
          const PlannerEntrance(
            delay: 150,
            child: PlannerCard(
              padding: 6,
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.calendar_today_outlined,
                    title: 'Week starts on',
                    value: 'Monday',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Reminder preview',
                    value: 'On',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.alarm_outlined,
                    title: 'Default reminder',
                    value: '10 minutes',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.volume_up_outlined,
                    title: 'Reminder sound',
                    value: 'DayLife',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.vibration_rounded,
                    title: 'Vibration',
                    value: 'On',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 175,
            child: PlannerSectionHeader(title: 'Permissions'),
          ),
          const SizedBox(height: 10),
          const PlannerEntrance(
            delay: 200,
            child: PlannerCard(
              padding: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 20,
                    color: PlannerColors.amber,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alarm & notification setup',
                          style: TextStyle(
                            color: PlannerColors.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Status and system settings will appear here when the local alarm engine is connected.',
                          style: TextStyle(
                            color: PlannerColors.muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 210,
            child: PlannerSectionHeader(title: 'Local data'),
          ),
          const SizedBox(height: 10),
          const PlannerEntrance(
            delay: 225,
            child: PlannerCard(
              padding: 6,
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.backup_outlined,
                    title: 'Backup & restore',
                    value: 'Available later',
                  ),
                  Divider(color: PlannerColors.line, height: 1),
                  _SettingRow(
                    icon: Icons.delete_outline_rounded,
                    title: 'Clear local data',
                    value: 'Protected',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 190,
            child: PlannerSectionHeader(title: 'About'),
          ),
          const SizedBox(height: 10),
          const PlannerEntrance(
            delay: 220,
            child: PlannerCard(
              padding: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DayLife',
                    style: TextStyle(
                      color: PlannerColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Plan your day. Live your life.',
                    style: TextStyle(color: PlannerColors.muted, fontSize: 13),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'UI preview · Version 1.0',
                    style: TextStyle(color: PlannerColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 19, color: PlannerColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: PlannerColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: PlannerColors.muted, fontSize: 13),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right_rounded,
            color: PlannerColors.muted,
            size: 19,
          ),
        ],
      ),
    );
  }
}
