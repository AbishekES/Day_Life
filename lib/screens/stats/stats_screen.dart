import 'dart:async';

import 'package:flutter/material.dart' hide DateUtils;
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();

    final today = DateTime.now();
    final compactToday = DateUtils.compactDate(today);
    final compact14 = DateUtils.compactDate(
        today.subtract(const Duration(days: 13)));

    // Recomputes whenever tasks or instances change.
    final combined = Rx.combineLatest<Object, List<Object>>([
      scope.tasks.watchAll().map((l) => l as List<Object>),
      scope.db
          .watchInstancesBetween(compact14, compactToday)
          .map((l) => l as List<Object>),
    ], (events) => [
          events[0] as List<Task>,
          events[1] as List<RoutineInstance>,
        ]);

    return ListView(
      padding: const EdgeInsets.all(AppTheme.pageMargin),
      children: [
        GuestBanner(),
        Text(
          'Statistics',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        StreamBuilder<List<Object>>(
          stream: combined,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final tasks = snap.data![0] as List<Task>;
            final instances = snap.data![1] as List<RoutineInstance>;
            final days = _DayStats.build14Days(
                tasks: tasks, instances: instances);
            final weekly = _WeeklyStats.of(days);
            final streak = _StreakStats.of(days, instances, tasks);

            return Column(
              children: [
                // ---- KPI row ----
                Row(
                  children: [
                    Expanded(
                      child: _KpiCard(
                        icon: Icons.verified,
                        label: 'Completion',
                        value: weekly.completionLabel,
                        delta: weekly.completionDeltaLabel,
                        positive: weekly.completionImproved,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KpiCard(
                          icon: Icons.local_fire_department,
                          label: 'Streak',
                          value: '${streak.current}d',
                          delta: 'Best ${streak.best}d',
                          positive: true),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _KpiCard(
                  icon: Icons.self_improvement,
                  label: 'Routine consistency (14 d)',
                  value: weekly.consistencyLabel,
                  delta: weekly.consistencyDetail,
                  positive: true,
                ),
                const SizedBox(height: 12),
                // ---- Weekly productivity bar chart ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.pageMargin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Weekly Productivity · last 7 days',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              _weekLabel(today),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 6; i >= 0; i--)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${(days[days.length - 1 - i].rate * 100).round()}%',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                                color: c.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height:
                                            8 + (days[days.length - 1 - i].rate * 100),
                                        decoration: BoxDecoration(
                                          color: days[days.length - 1 - i]
                                                      .rate >=
                                                  0.5
                                              ? c.primaryContainer
                                              : c.surfaceContainerHigh,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _dayLetter(
                                            today
                                                .subtract(Duration(days: i))
                                                .weekday),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                                color: c.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // ---- 14-day consistency chart ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.pageMargin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Routine Consistency · last 14 days',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final d in days)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 1.5),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          height: 4 + (d.consistency * 96),
                                          decoration: BoxDecoration(
                                            color: d.expected == 0
                                                ? c.surfaceContainerHigh
                                                : d.consistency >= 0.5
                                                    ? c.success
                                                    : c.tertiaryContainer,
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final d in days)
                              Expanded(
                                child: Text(
                                  '${d.day.day % 10}/',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: c.onSurfaceVariant),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ],
    );
  }

  static String _dayLetter(int weekday) => switch (weekday) {
        1 => 'M',
        2 => 'T',
        3 => 'W',
        4 => 'T',
        5 => 'F',
        6 => 'S',
        _ => 'S',
      };

  static String _weekLabel(DateTime today) {
    final monday = today.subtract(
      Duration(days: today.weekday - 1),
    );
    final sunday = monday.add(const Duration(days: 6));
    return '${DateUtils.formatDay(DateUtils.compactDate(monday))} – '
        '${DateUtils.formatDay(DateUtils.compactDate(sunday))}';
  }
}

/// Per-day statistics: completion rate + routine consistency.
class _DayStats {
  const _DayStats({
    required this.day,
    required this.expected,
    required this.done,
    required this.expectedInstances,
    required this.doneInstances,
  });

  final DateTime day;
  final int expected; // due items (tasks + routine instances) on this day
  final int done;
  final int expectedInstances;
  final int doneInstances;

  double get rate => expected == 0 ? 0 : done / expected;
  double get consistency =>
      expectedInstances == 0 ? 0 : doneInstances / expectedInstances;

  static List<_DayStats> build14Days({
    required List<Task> tasks,
    required List<RoutineInstance> instances,
  }) {
    final now = DateTime.now();
    final result = <_DayStats>[];
    for (var i = 13; i >= 0; i--) {
      final day = DateUtils.startOfDay(now.subtract(Duration(days: i)));
      final ds = day.millisecondsSinceEpoch;
      final de =
          DateUtils.endOfDay(day).millisecondsSinceEpoch;
      final compact = DateUtils.compactDate(day);

      final dueTasks =
          tasks.where((t) => t.dueAt != null && t.dueAt! >= ds && t.dueAt! <= de);
      final doneTasks = dueTasks.where((t) => t.completed);
      final dayInstances = instances
          .where((i2) => i2.date == compact && !i2.completed)
          .length;
      final doneInstances =
          instances.where((i2) => i2.date == compact && i2.completed).length;
      final expected = doneTasks.length +
          (dueTasks.length - doneTasks.length) +
          dayInstances;
      result.add(_DayStats(
        day: day,
        expected: expected,
        done: doneTasks.length + doneInstances,
        expectedInstances: doneInstances + dayInstances,
        doneInstances: doneInstances,
      ));
    }
    return result;
  }
}

class _WeeklyStats {
  const _WeeklyStats({
    required this.completionLabel,
    required this.completionDeltaLabel,
    required this.completionImproved,
    required this.consistencyLabel,
    required this.consistencyDetail,
  });

  final String completionLabel;
  final String completionDeltaLabel;
  final bool completionImproved;
  final String consistencyLabel;
  final String consistencyDetail;

  factory _WeeklyStats.of(List<_DayStats> days) {
    // Days 0..6 = oldest..newest; "this week" = last 7, "last week" = prior.
    final thisWeek = days.sublist(days.length - 7);
    double rateOf(List<_DayStats> slice) {
      final exp = slice.fold(0, (a, d) => a + d.expected);
      final done = slice.fold(0, (a, d) => a + d.done);
      return exp == 0 ? 0 : done / exp;
    }

    final now = rateOf(thisWeek);
    final exp = thisWeek.fold(0, (a, d) => a + d.expectedInstances);
    final done = thisWeek.fold(0, (a, d) => a + d.doneInstances);
    final consistency = exp == 0 ? 0.0 : done / exp;
    final completedPct = exp == 0 ? 0 : done * 100 ~/ exp;

    return _WeeklyStats(
      completionLabel: '${(now * 100).round()}%',
      completionDeltaLabel:
          '${(now * 100).round()}% vs previous',
      completionImproved: now >= 0.5,
      consistencyLabel: '${(consistency * 100).round()}%',
      consistencyDetail: '$completedPct / $exp steps',
    );
  }
}

class _StreakStats {
  const _StreakStats({required this.current, required this.best});

  final int current;
  final int best;

  factory _StreakStats.of(
      List<_DayStats> days, List<RoutineInstance> instances, List<Task> tasks) {
    // "Best" across the 14-day window: longest run of days with progress.
    var best = 0;
    var run = 0;
    for (final d in days) {
      if (d.done > 0 || (d.expected == 0 && d.expectedInstances > 0)) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    // Current streak: count back from today while days have progress; a day
    // with nothing scheduled neither breaks nor extends the streak.
    var current = 0;
    for (var i = days.length - 1; i >= 0; i--) {
      final d = days[i];
      if (d.done > 0) {
        current++;
      } else if (d.expected > 0 && d.done < d.expected) {
        // Incomplete but scheduled: stops the "clean" streak count.
        break;
      }
      // Days with no scheduled items are skipped.
    }
    return _StreakStats(current: current, best: best);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.delta,
    required this.positive,
    this.tall = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String delta;
  final bool positive;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: c.surfaceContainerHigh,
                  child: Icon(icon, size: 16, color: c.onSurfaceVariant),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: positive ? c.success : c.error,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              delta,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: c.onSurfaceVariant),
            ),
            if (tall) const Spacer(),
          ],
        ),
      ),
    );
  }
}
