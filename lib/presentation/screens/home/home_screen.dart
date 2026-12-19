import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String _dateLabel() {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PlannerEntrance(child: _OfflineStatus()),
        const SizedBox(height: 12),
        PlannerEntrance(
          child: PlannerCard(
            padding: 22,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff101b26), Color(0xff1c3c58)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlannerEyebrow('TODAY · ${_dateLabel().toUpperCase()}'),
                const SizedBox(height: 10),
                Text(
                  '${_greeting()},\nmake today count.',
                  style: plannerDisplayStyle(36),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Make time for what matters.',
                  style: TextStyle(color: PlannerColors.muted, fontSize: 15),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '3 of 6 tasks complete',
                            style: TextStyle(
                              color: PlannerColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 10),
                          PlannerProgressBar(value: .5),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    _RoundProgress(value: '50%'),
                  ],
                ),
                const SizedBox(height: 16),
                PlannerPress(
                  onTap: () => context.go(RouteNames.planner),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: PlannerColors.blue,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          color: PlannerColors.shadowInk,
                          size: 20,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Plan a routine',
                          style: TextStyle(
                            color: PlannerColors.shadowInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PlannerEntrance(delay: 50, child: PlannerWeekStrip()),
        const SizedBox(height: 22),
        const PlannerEntrance(
          delay: 90,
          child: PlannerSectionHeader(
            title: 'Your day at a glance',
            trailing: '4 shortcuts',
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _QuickLink(
                  width: width,
                  title: 'Timeline',
                  subtitle: 'See what’s next',
                  icon: Icons.view_timeline_outlined,
                  color: PlannerColors.cyan,
                  route: RouteNames.timeline,
                  delay: 120,
                ),
                _QuickLink(
                  width: width,
                  title: 'Calendar',
                  subtitle: 'Plan the week',
                  icon: Icons.calendar_month_outlined,
                  color: PlannerColors.purple,
                  route: RouteNames.calendar,
                  delay: 150,
                ),
                _QuickLink(
                  width: width,
                  title: 'Progress',
                  subtitle: 'Review your wins',
                  icon: Icons.insights_outlined,
                  color: PlannerColors.green,
                  route: RouteNames.stats,
                  delay: 180,
                ),
                _QuickLink(
                  width: width,
                  title: 'Morning routine',
                  subtitle: '3 of 5 steps done',
                  icon: Icons.wb_sunny_outlined,
                  color: PlannerColors.amber,
                  route: RouteNames.planner,
                  delay: 210,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        const PlannerEntrance(
          delay: 240,
          child: PlannerSectionHeader(
            title: 'Coming up',
            trailing: 'View timeline',
          ),
        ),
        const SizedBox(height: 10),
        PlannerEntrance(
          delay: 270,
          child: Column(
            children: [
              PlannerTaskRow(
                time: '9:30',
                title: 'Deep work session',
                detail: 'Work · until 11:00 AM',
                status: 'In progress',
                color: PlannerColors.cyan,
                icon: Icons.laptop_outlined,
                onTap: () => context.go(RouteNames.timeline),
              ),
              PlannerTaskRow(
                time: '12:00',
                title: 'Lunch break',
                detail: 'Personal · 45 minutes',
                status: 'Upcoming',
                color: PlannerColors.amber,
                icon: Icons.restaurant_outlined,
                onTap: () => context.go(RouteNames.timeline),
              ),
              PlannerTaskRow(
                time: '4:30',
                title: 'Afternoon workout',
                detail: 'Fitness · alarm set',
                status: 'Upcoming',
                color: PlannerColors.green,
                icon: Icons.fitness_center_rounded,
                onTap: () => context.go(RouteNames.planner),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OfflineStatus extends StatelessWidget {
  const _OfflineStatus();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Offline status: local planning remains available',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: PlannerColors.green.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: PlannerColors.green.withValues(alpha: .22)),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 16,
              color: PlannerColors.green,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Local planning stays available offline',
                style: TextStyle(
                  color: PlannerColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    required this.delay,
  });

  final double width;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: PlannerEntrance(
        delay: delay,
        child: PlannerPress(
          onTap: () => context.go(route),
          child: PlannerCard(
            padding: 13,
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PlannerColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PlannerColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundProgress extends StatelessWidget {
  const _RoundProgress({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: PlannerColors.blue.withValues(alpha: .35),
          width: 5,
        ),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: PlannerColors.ink,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
