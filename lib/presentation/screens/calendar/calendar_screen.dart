import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  static const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _eventDays = [3, 5, 12, 19, 22, 27];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PlannerEntrance(
          child: PlannerSectionHeader(
            title: 'December 2026',
            trailing: 'MONTH',
          ),
        ),
        const SizedBox(height: 12),
        const PlannerEntrance(delay: 35, child: _CalendarViewTabs()),
        const SizedBox(height: 12),
        PlannerEntrance(
          delay: 50,
          child: PlannerCard(
            padding: 14,
            child: Column(
              children: [
                Row(
                  children: _weekdays
                      .map(
                        (day) => Expanded(
                          child: Center(
                            child: Text(
                              day,
                              style: const TextStyle(
                                color: PlannerColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cellWidth = (constraints.maxWidth - 6 * 5) / 7;
                    return Wrap(
                      spacing: 5,
                      runSpacing: 7,
                      children: List.generate(35, (slot) {
                        final day = slot;
                        if (day == 0 || day > 31) {
                          return SizedBox(width: cellWidth, height: 42);
                        }

                        final selected = day == 19;
                        final hasEvents = _eventDays.contains(day);
                        final foreground = selected
                            ? PlannerColors.shadowInk
                            : PlannerColors.ink;

                        return SizedBox(
                          width: cellWidth,
                          height: 42,
                          child: PlannerPress(
                            onTap: () => context.go(RouteNames.timeline),
                            child: Container(
                              decoration: BoxDecoration(
                                color: selected
                                    ? PlannerColors.blue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: hasEvents
                                          ? (selected
                                                ? PlannerColors.shadowInk
                                                : PlannerColors.cyan)
                                          : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PlannerEntrance(
          delay: 90,
          child: PlannerCard(
            padding: 12,
            child: Row(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 18,
                  color: PlannerColors.purple,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'All-day',
                    style: TextStyle(
                      color: PlannerColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'No items',
                  style: TextStyle(color: PlannerColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PlannerEntrance(delay: 100, child: PlannerWeekStrip()),
        const SizedBox(height: 22),
        const PlannerEntrance(
          delay: 140,
          child: PlannerSectionHeader(
            title: 'Thursday, December 19',
            trailing: '3 items',
          ),
        ),
        const SizedBox(height: 10),
        PlannerEntrance(
          delay: 180,
          child: Column(
            children: [
              PlannerTaskRow(
                time: '9:30',
                title: 'Deep work session',
                detail: 'Work · Focus block',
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
                detail: 'Fitness · routine',
                status: 'Upcoming',
                color: PlannerColors.purple,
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

class _CalendarViewTabs extends StatelessWidget {
  const _CalendarViewTabs();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PlannerColors.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PlannerColors.line),
      ),
      child: const Row(
        children: [
          Expanded(child: _CalendarTab(label: 'Day')),
          Expanded(child: _CalendarTab(label: 'Week')),
          Expanded(child: _CalendarTab(label: 'Month', selected: true)),
        ],
      ),
    );
  }
}

class _CalendarTab extends StatelessWidget {
  const _CalendarTab({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      label: '$label calendar view',
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? PlannerColors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? PlannerColors.shadowInk : PlannerColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
