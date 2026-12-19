import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlannerSecondaryShell(
      title: 'Routine detail',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlannerEntrance(
            child: PlannerCard(
              padding: 20,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff101b26), Color(0xff1c3c58)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PlannerEyebrow('DAILY ROUTINE · 7:00 AM'),
                  const SizedBox(height: 12),
                  Text('Morning routine', style: plannerDisplayStyle(30)),
                  const SizedBox(height: 8),
                  const Text(
                    'A steady start, one small step at a time.',
                    style: TextStyle(
                      color: PlannerColors.muted,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _RoutineMetaChip(
                        icon: Icons.schedule_outlined,
                        label: '7:00–7:45 AM',
                      ),
                      _RoutineMetaChip(
                        icon: Icons.calendar_view_week_outlined,
                        label: 'Mon–Sun',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '3 of 5 steps complete',
                              style: TextStyle(
                                color: PlannerColors.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 10),
                            PlannerProgressBar(
                              value: .6,
                              color: PlannerColors.green,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 14),
                      _RoutineProgress(),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const PlannerEntrance(
            delay: 60,
            child: PlannerSectionHeader(
              title: 'Routine steps',
              trailing: 'ABOUT 45 MIN',
            ),
          ),
          const SizedBox(height: 10),
          PlannerEntrance(
            delay: 100,
            child: PlannerCard(
              padding: 8,
              child: Column(
                children: const [
                  _RoutineStep(
                    title: 'Drink a glass of water',
                    subtitle: 'A refreshing first step',
                    complete: true,
                    color: PlannerColors.cyan,
                  ),
                  _RoutineStep(
                    title: 'Stretch',
                    subtitle: 'Five minutes to wake up',
                    complete: true,
                    color: PlannerColors.purple,
                  ),
                  _RoutineStep(
                    title: 'Review today’s plan',
                    subtitle: 'Choose what matters most',
                    complete: true,
                    color: PlannerColors.blue,
                  ),
                  _RoutineStep(
                    title: 'Make breakfast',
                    subtitle: 'A little fuel for the morning',
                    complete: false,
                    color: PlannerColors.amber,
                  ),
                  _RoutineStep(
                    title: 'Go for a walk',
                    subtitle: 'Take a few minutes outside',
                    complete: false,
                    color: PlannerColors.green,
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const PlannerEntrance(
            delay: 150,
            child: PlannerSectionHeader(title: 'Next on your timeline'),
          ),
          const SizedBox(height: 10),
          PlannerEntrance(
            delay: 190,
            child: PlannerTaskRow(
              time: '9:30',
              title: 'Deep work session',
              detail: 'Work · 90 minutes',
              status: 'In progress',
              color: PlannerColors.cyan,
              icon: Icons.laptop_outlined,
              onTap: () => context.go(RouteNames.timeline),
            ),
          ),
          const SizedBox(height: 8),
          PlannerEntrance(
            delay: 230,
            child: PlannerPress(
              onTap: () => context.go(RouteNames.home),
              child: const PlannerCard(
                padding: 14,
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_back_rounded,
                      color: PlannerColors.blue,
                      size: 19,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Back to your day',
                      style: TextStyle(
                        color: PlannerColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutineMetaChip extends StatelessWidget {
  const _RoutineMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: PlannerColors.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PlannerColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: PlannerColors.muted),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: PlannerColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutineStep extends StatelessWidget {
  const _RoutineStep({
    required this.title,
    required this.subtitle,
    required this.complete,
    required this.color,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool complete;
  final Color color;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 12, 8, isLast ? 12 : 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: complete
                  ? color.withValues(alpha: .18)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: complete ? color : PlannerColors.line,
                width: 1.5,
              ),
            ),
            child: complete
                ? Icon(Icons.check_rounded, color: color, size: 17)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: complete ? PlannerColors.muted : PlannerColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    decoration: complete ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: PlannerColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '8 min',
            style: TextStyle(color: PlannerColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _RoutineProgress extends StatelessWidget {
  const _RoutineProgress();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: PlannerColors.green, width: 4),
      ),
      child: const Text(
        '60%',
        style: TextStyle(
          color: PlannerColors.ink,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
