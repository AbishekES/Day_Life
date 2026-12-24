import 'dart:async';

import 'package:flutter/material.dart' hide DateUtils;
import 'package:rxdart/rxdart.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../database/app_database.dart';
import '../../state/auth_provider.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final auth = context.watch<AuthProvider>();
    final scope = context.watch<DataScope>();

    final now = DateTime.now();
    final greeting = switch (now.hour) {
      _ when now.hour < 12 => 'Good morning',
      _ when now.hour < 18 => 'Good afternoon',
      _ => 'Good evening',
    };

    final today = DateUtils.startOfDay(now);
    final dayStart = today.millisecondsSinceEpoch;
    final dayEnd = DateUtils.endOfDay(today).millisecondsSinceEpoch;
    final compactToday = DateUtils.compactToday();
    final dateLabel =
        '${DateUtils.formatDay(compactToday)} · Today';

    final combined = Rx.combineLatest<Object, List<Object>>([
      scope.tasks.watchAll().map((l) => l as List<Object>),
      scope.events.watchRange(dayStart, dayEnd).map((l) => l as List<Object>),
      scope.db.watchInstancesForDate(compactToday).map((l) => l as List<Object>),
      scope.db.watchReminders().map((l) => l as List<Object>),
    ], (events) => [
          events[0] as List<Task>,
          events[1] as List<CalendarEvent>,
          events[2] as List<JoinedInstance>,
          events[3] as List<Reminder>,
        ]);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.pageMargin,
            vertical: 12,
          ),
          children: [
            GuestBanner(),
            Text(greeting, style: Theme.of(context).textTheme.headlineMedium),
            Text(
              dateLabel,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            _ProgressCard(combined: combined),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push('/task/new'),
                    icon: const Icon(Icons.add_task, size: 18),
                    label: const Text('Add Task'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/reminders'),
                    icon: const Icon(Icons.alarm, size: 18),
                    label: const Text('Set Alarm'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.pageMargin),
                child: StreamBuilder<List<Object>>(
                  stream: combined,
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final tasks = snap.data![0] as List<Task>;
                    final events = snap.data![1] as List<CalendarEvent>;
                    final instances = snap.data![2] as List<JoinedInstance>;
                    final reminders = snap.data![3] as List<Reminder>;
                    final nowMs = DateTime.now().millisecondsSinceEpoch;

                    final todayTasks = tasks
                        .where((t) =>
                            t.dueAt != null &&
                            t.dueAt! >= dayStart &&
                            t.dueAt! <= dayEnd)
                        .toList()
                      ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
                    final doneTasks = todayTasks.where((t) => t.completed).toList();
                    final openTasks = todayTasks.where((t) => !t.completed).toList();
                    final doneInst =
                        instances.where((i) => i.instance.completed).toList();
                    final openInst = instances.where((i) => !i.instance.completed).toList();
                    final missedReminders = reminders
                        .where((r) => !r.fired && r.fireAt < nowMs)
                        .toList();

                    final totalItems = doneTasks.length +
                        openTasks.length +
                        doneInst.length +
                        openInst.length;

                    return _ScheduleList(
                      openInst: openInst,
                      openTasks: openTasks,
                      events: events,
                      doneInst: doneInst,
                      doneTasks: doneTasks,
                      missedReminders: missedReminders,
                      totalItems: totalItems,
                      nowMs: nowMs,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/task/new'),
        icon: const Icon(Icons.add_task),
        label: const Text('Add Task'),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.combined});

  final Stream<List<Object>> combined;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: StreamBuilder<List<Object>>(
          stream: combined,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final tasks = snap.data![0] as List<Task>;
            final instances = snap.data![2] as List<JoinedInstance>;
            final reminders = snap.data![3] as List<Reminder>;
            final nowMs = DateTime.now().millisecondsSinceEpoch;

            final day = DateUtils.startOfDay(DateTime.now());
            final ds = day.millisecondsSinceEpoch;
            final de = DateUtils.endOfDay(day).millisecondsSinceEpoch;
            final todayTasks = tasks
                .where((t) => t.dueAt != null && t.dueAt! >= ds && t.dueAt! <= de)
                .toList();
            final doneItems =
                todayTasks.where((t) => t.completed).length +
                    instances.where((i) => i.instance.completed).length;
            final totalItems = todayTasks.length + instances.length;
            final progress = totalItems == 0 ? 0.0 : doneItems / totalItems;
            final nextAlarm = reminders
                .where((r) => !r.fired && r.fireAt >= nowMs)
                .toList()
              ..sort((a, b) => a.fireAt.compareTo(b.fireAt));

            return Row(
              children: [
                ProgressRing(value: progress, label: '${(progress * 100).round()}%'),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily progress', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        totalItems == 0
                            ? 'Nothing scheduled yet'
                            : '$doneItems of $totalItems done',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      if (nextAlarm.isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.alarm, size: 14, color: c.tertiary),
                            const SizedBox(width: 4),
                            Text(
                              'Alarm ${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(nextAlarm.first.fireAt))}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.tertiary),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ScheduleList extends StatelessWidget {
  const _ScheduleList({
    required this.openInst,
    required this.openTasks,
    required this.events,
    required this.doneInst,
    required this.doneTasks,
    required this.missedReminders,
    required this.totalItems,
    required this.nowMs,
  });

  final List<JoinedInstance> openInst;
  final List<Task> openTasks;
  final List<CalendarEvent> events;
  final List<JoinedInstance> doneInst;
  final List<Task> doneTasks;
  final List<Reminder> missedReminders;
  final int totalItems;
  final int nowMs;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                "Today's Schedule",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              '$totalItems items',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: c.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (totalItems == 0 && missedReminders.isEmpty)
          const EmptyState(
            icon: Icons.schedule,
            title: 'Nothing scheduled for today',
            hint: 'Add a task or set an alarm to get started.',
          )
        else
          Column(
            children: [
              for (final i in openInst)
                _ScheduleRow(
                  key: ValueKey('i${i.instance.id}'),
                  icon: iconFor(i.routine.icon),
                  color: c.primary,
                  title: i.routine.name,
                  subtitle: DateUtils.minutesToTime(i.routine.timeOfDay),
                  status: 'pending',
                  statusLabel: 'Routine',
                  trailing: Checkbox(
                    value: i.instance.completed,
                    onChanged: (_) => scope.routines.toggleInstance(i.instance.id),
                  ),
                ),
              for (final t in openTasks)
                _ScheduleRow(
                  key: ValueKey('t${t.id}'),
                  icon: Icons.check_box_outline_blank,
                  color: AppTheme.priorityColor(c, t.priority),
                  title: t.title,
                  subtitle:
                      '${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(t.dueAt!))}${t.category != null ? ' · ${t.category}' : ''}',
                  status: t.dueAt! < nowMs ? 'missed' : 'upcoming',
                  statusLabel: t.dueAt! < nowMs ? 'Missed' : 'Active',
                  trailing: Checkbox(
                    value: t.completed,
                    onChanged: (_) => scope.tasks.toggleCompleted(t.id),
                  ),
                ),
              for (final e in events)
                _ScheduleRow(
                  key: ValueKey('e${e.id}'),
                  icon: Icons.event,
                  color: Color(e.color),
                  title: e.title,
                  subtitle: e.location?.isNotEmpty ?? false
                      ? '${_timeRange(e)} · ${e.location}'
                      : _timeRange(e),
                  status: e.startAt < nowMs && e.endAt >= nowMs
                      ? 'in-progress'
                      : e.endAt < nowMs
                          ? 'completed'
                          : 'upcoming',
                  statusLabel: e.startAt < nowMs && e.endAt >= nowMs
                      ? 'In progress'
                      : e.endAt < nowMs
                          ? 'Done'
                          : 'Upcoming',
                ),
              if (doneTasks.isNotEmpty || doneInst.isNotEmpty) ...[
                const Divider(),
                Text(
                  'Completed',
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: c.success),
                ),
                for (final i in doneInst)
                  _ScheduleRow(
                    key: ValueKey('id${i.instance.id}'),
                    icon: iconFor(i.routine.icon),
                    color: c.success,
                    title: i.routine.name,
                    subtitle: DateUtils.minutesToTime(i.routine.timeOfDay),
                    status: 'completed',
                    statusLabel: 'Done',
                    strikethrough: true,
                    trailing: Checkbox(
                      value: i.instance.completed,
                      onChanged: (_) => scope.routines.toggleInstance(i.instance.id),
                    ),
                  ),
                for (final t in doneTasks)
                  _ScheduleRow(
                    key: ValueKey('td${t.id}'),
                    icon: Icons.check_circle,
                    color: c.success,
                    title: t.title,
                    subtitle: DateUtils.formatTime(
                        DateTime.fromMillisecondsSinceEpoch(t.dueAt!)),
                    status: 'completed',
                    statusLabel: 'Done',
                    strikethrough: true,
                    trailing: Checkbox(
                      value: t.completed,
                      onChanged: (_) => scope.tasks.toggleCompleted(t.id),
                    ),
                  ),
              ],
              for (final r in missedReminders)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ScheduleRow(
                          key: ValueKey('r${r.id}'),
                          icon: Icons.notifications_active,
                          color: c.error,
                          title: r.title,
                          subtitle:
                              '${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(r.fireAt))} · ${r.channel == 'alarms' ? 'Alarm' : 'Reminder'}',
                          status: 'missed',
                          statusLabel: 'Missed',
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go('/reminders'),
                        child: const Text('Review'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  String _timeRange(CalendarEvent e) =>
      '${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(e.startAt))} – ${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(e.endAt))}';
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.statusLabel,
    this.trailing,
    this.strikethrough = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String status;
  final String statusLabel;
  final Widget? trailing;
  final bool strikethrough;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        decoration: strikethrough
                            ? TextDecoration.lineThrough
                            : null,
                        color: strikethrough ? c.onSurfaceVariant : c.onSurface,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: c.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          const SizedBox(width: 8),
          StatusChip(status: status, label: statusLabel),
        ],
      ),
    );
  }
}
