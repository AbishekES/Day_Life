import 'package:flutter/material.dart';

import '../../widgets/planner/planner_ui.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _completion = [.62, .83, .74, .92, .68, .54, .81];
  static const _consistency = [
    .35,
    .8,
    .55,
    .95,
    .66,
    .42,
    .9,
    .6,
    .78,
    .48,
    .94,
    .7,
    .55,
    .85,
    .62,
    .98,
    .44,
    .76,
    .9,
    .58,
    .82,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PlannerEntrance(
          child: PlannerSectionHeader(
            title: 'Your progress',
            trailing: 'THIS WEEK',
          ),
        ),
        const SizedBox(height: 6),
        const PlannerEntrance(
          delay: 35,
          child: Text(
            'Small steps add up. Here’s how your week is taking shape.',
            style: TextStyle(
              color: PlannerColors.muted,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PlannerEntrance(delay: 55, child: _StatsPeriodTabs()),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: width,
                  child: const PlannerEntrance(
                    delay: 70,
                    child: PlannerMetricCard(
                      label: 'Tasks completed',
                      value: '24',
                      detail: 'of 31 planned',
                      icon: Icons.check_circle_outline_rounded,
                      color: PlannerColors.green,
                    ),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const PlannerEntrance(
                    delay: 100,
                    child: PlannerMetricCard(
                      label: 'Completion rate',
                      value: '78%',
                      detail: '+8% from last week',
                      icon: Icons.trending_up_rounded,
                      color: PlannerColors.cyan,
                    ),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const PlannerEntrance(
                    delay: 130,
                    child: PlannerMetricCard(
                      label: 'Current streak',
                      value: '6 days',
                      detail: 'Keep your rhythm going',
                      icon: Icons.local_fire_department_outlined,
                      color: PlannerColors.amber,
                    ),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: const PlannerEntrance(
                    delay: 160,
                    child: PlannerMetricCard(
                      label: 'Focus time',
                      value: '18h',
                      detail: 'Across 12 sessions',
                      icon: Icons.timer_outlined,
                      color: PlannerColors.purple,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        PlannerEntrance(
          delay: 200,
          child: PlannerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PlannerSectionHeader(
                  title: 'Weekly completion',
                  trailing: '78% average',
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 150,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List.generate(_days.length, (index) {
                      final value = _completion[index];
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${(value * 100).round()}',
                                style: const TextStyle(
                                  color: PlannerColors.muted,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: value,
                                    child: Container(
                                      width: 18,
                                      decoration: BoxDecoration(
                                        color: index == 3
                                            ? PlannerColors.blue
                                            : PlannerColors.cyan.withValues(
                                                alpha: .55,
                                              ),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _days[index],
                                style: const TextStyle(
                                  color: PlannerColors.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PlannerEntrance(
          delay: 240,
          child: PlannerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PlannerSectionHeader(
                  title: 'Routine consistency',
                  trailing: 'Last 3 weeks',
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your habits are becoming part of the day.',
                  style: TextStyle(color: PlannerColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cellWidth = (constraints.maxWidth - 8 * 6) / 7;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _consistency
                          .map(
                            (value) => Container(
                              width: cellWidth,
                              height: cellWidth.clamp(18, 30),
                              decoration: BoxDecoration(
                                color: PlannerColors.green.withValues(
                                  alpha: .15 + value * .75,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Less',
                      style: TextStyle(
                        color: PlannerColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    SizedBox(width: 6),
                    _HeatLegend(),
                    SizedBox(width: 6),
                    Text(
                      'More',
                      style: TextStyle(
                        color: PlannerColors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatsPeriodTabs extends StatelessWidget {
  const _StatsPeriodTabs();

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
          Expanded(child: _StatsPeriodTab(label: 'Day')),
          Expanded(child: _StatsPeriodTab(label: 'Week', selected: true)),
          Expanded(child: _StatsPeriodTab(label: 'Month')),
        ],
      ),
    );
  }
}

class _StatsPeriodTab extends StatelessWidget {
  const _StatsPeriodTab({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      label: '$label statistics',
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

class _HeatLegend extends StatelessWidget {
  const _HeatLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        4,
        (index) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            color: PlannerColors.green.withValues(alpha: .25 + index * .2),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}
