import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
          PlannerEntrance(
            child: PlannerCard(
              padding: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PlannerEyebrow('Thursday · December 19'),
                  const SizedBox(height: 8),
                  Text(
                    'A clear view of today.',
                    style: plannerDisplayStyle(27),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '6 planned blocks · 3 completed',
                    style: TextStyle(color: PlannerColors.muted, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const PlannerEntrance(delay: 50, child: PlannerWeekStrip()),
          const SizedBox(height: 22),
          const PlannerEntrance(
            delay: 90,
            child: PlannerSectionHeader(
              title: 'Today’s schedule',
              trailing: '6 blocks',
            ),
          ),
          const SizedBox(height: 10),
          PlannerEntrance(
            delay: 130,
            child: Column(
              children: [
                PlannerTaskRow(
                  time: '7:00',
                  title: 'Morning routine',
                  detail: 'Routine · 45 minutes',
                  status: 'Completed',
                  color: PlannerColors.green,
                  icon: Icons.wb_sunny_outlined,
                  onTap: () => context.go(RouteNames.planner),
                ),
                PlannerTaskRow(
                  time: '8:00',
                  title: 'Breakfast & planning',
                  detail: 'Personal · 30 minutes',
                  status: 'Completed',
                  color: PlannerColors.green,
                  icon: Icons.coffee_outlined,
                ),
                PlannerTaskRow(
                  time: '9:30',
                  title: 'Deep work session',
                  detail: 'Work · until 11:00 AM',
                  status: 'In progress',
                  color: PlannerColors.cyan,
                  icon: Icons.laptop_outlined,
                ),
                PlannerTaskRow(
                  time: '12:00',
                  title: 'Lunch break',
                  detail: 'Personal · 45 minutes',
                  status: 'Upcoming',
                  color: PlannerColors.amber,
                  icon: Icons.restaurant_outlined,
                ),
                PlannerTaskRow(
                  time: '4:30',
                  title: 'Afternoon workout',
                  detail: 'Fitness · start alarm',
                  status: 'Upcoming',
                  color: PlannerColors.purple,
                  icon: Icons.fitness_center_rounded,
                  onTap: () => context.go(RouteNames.planner),
                ),
                PlannerTaskRow(
                  time: '9:30',
                  title: 'Read & wind down',
                  detail: 'Study · 30 minutes',
                  status: 'Upcoming',
                  color: PlannerColors.blue,
                  icon: Icons.menu_book_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          PlannerEntrance(
            delay: 180,
            child: PlannerPress(
              onTap: () => context.go(RouteNames.planner),
              child: const PlannerCard(
                padding: 15,
                child: Row(
                  children: [
                    Icon(Icons.repeat_rounded, color: PlannerColors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Open routine details',
                        style: TextStyle(
                          color: PlannerColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: PlannerColors.muted,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
