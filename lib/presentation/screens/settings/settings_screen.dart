import 'package:flutter/material.dart';

import '../../widgets/planner/planner_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlannerSecondaryShell(
      title: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PlannerEntrance(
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
                          'Your DayLife',
                          style: TextStyle(
                            color: PlannerColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Personal planner · Local preview',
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
