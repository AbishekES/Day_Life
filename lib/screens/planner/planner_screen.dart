import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            const GuestBanner(),
            const TabBar(
              tabs: [
                Tab(text: 'Routines'),
                Tab(text: 'Tasks'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _RoutinesTab(onNewRoutine: () => context.push('/routine/new')),
                  _TasksTab(onNewTask: () => context.push('/task/new')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Routines tab
// ---------------------------------------------------------------------------

class _RoutinesTab extends StatelessWidget {
  const _RoutinesTab({required this.onNewRoutine});

  final VoidCallback onNewRoutine;

  @override
  Widget build(BuildContext context) {
    final scope = context.read<DataScope>();
    final c = paletteOf(context);
    final compactToday = DateUtils.compactToday();
    return RefreshIndicator(
      onRefresh: () => Future.wait([
        scope.routines.ensureToday(),
        scope.reminders.rescheduleAll(),
      ]),
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: StreamBuilder<List<JoinedInstance>>(
                stream: scope.db.watchInstancesForDate(compactToday),
                builder: (context, snap) {
                  final instances = snap.data ?? const <JoinedInstance>[];
                  final done =
                      instances.where((i) => i.instance.completed).length;
                  final progress = instances.isEmpty ? 0.0 : done / instances.length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Today',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          if (instances.isNotEmpty)
                            Text(
                              '$done of ${instances.length} · ${(progress * 100).round()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.primary),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (instances.isEmpty)
                        const EmptyState(
                          icon: Icons.self_improvement,
                          title: 'No routines scheduled today',
                          hint: 'Create a routine to build a daily habit.',
                        )
                      else
                        for (final i in [
                          ...instances.where((i) => !i.instance.completed).toList(),
                          ...instances.where((i) => i.instance.completed).toList(),
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: (i.instance.completed
                                              ? c.success
                                              : c.primary)
                                          .withValues(alpha: 0.15),
                                  child: Icon(
                                    iconFor(i.routine.icon),
                                    size: 16,
                                    color: i.instance.completed
                                        ? c.success
                                        : c.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        i.routine.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              decoration: i.instance.completed
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                      ),
                                      Text(
                                        DateUtils.minutesToTime(i.routine.timeOfDay),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(color: c.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                                Checkbox(
                                  value: i.instance.completed,
                                  onChanged: (_) =>
                                      scope.routines.toggleInstance(i.instance.id),
                                ),
                              ],
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: StreamBuilder<List<Routine>>(
                stream: scope.routines.watchAll(),
                builder: (context, snap) {
                  final routines = snap.data ?? const <Routine>[];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'My Routines',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: onNewRoutine,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('New Routine'),
                          ),
                        ],
                      ),
                      if (routines.isEmpty)
                        const EmptyState(
                          icon: Icons.self_improvement,
                          title: 'No routines yet',
                          hint: 'Build your first habit.',
                        )
                      else
                        for (final r in routines)
                          Dismissible(
                            key: ValueKey('r${r.id}'),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) async {
                              final messenger = ScaffoldMessenger.of(context);
                              await scope.routines.remove(r.id);
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Routine deleted')),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor:
                                        c.secondaryContainer.withValues(alpha: 0.4),
                                    child: Icon(
                                      iconFor(r.icon),
                                      color: c.onSecondaryContainer,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.name,
                                          style:
                                              Theme.of(context).textTheme.titleSmall,
                                        ),
                                        Text(
                                          _scheduleLabel(r),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(color: c.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: r.enabled,
                                    onChanged: (v) =>
                                        scope.routines.update(id: r.id, enabled: v),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _scheduleLabel(Routine r) {
    switch (r.scheduleType) {
      case 'weekly':
        final letters = 'MTWTFSS'.split('');
        final days = r.daysOfWeek
            .split(',')
            .where((e) => e.trim().isNotEmpty)
            .map(int.tryParse)
            .whereType<int>()
            .toList();
        if (days.length == 7) return 'Every day';
        if (days.isEmpty) return 'Weekly (no days)';
        return days.map((d) => letters[d - 1]).join(' · ');
      case 'monthly':
        final m = int.tryParse(r.daysOfWeek.trim());
        return m == null ? 'Monthly' : 'Monthly · day $m';
      default:
        return 'Daily · ${DateUtils.minutesToTime(r.timeOfDay)}';
    }
  }
}

// ---------------------------------------------------------------------------
// Tasks tab
// ---------------------------------------------------------------------------

enum _TaskFilter { all, active, done }

class _TasksTab extends StatefulWidget {
  const _TasksTab({required this.onNewTask});

  final VoidCallback onNewTask;

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  _TaskFilter _filter = _TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final scope = context.read<DataScope>();
    final c = paletteOf(context);
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Row(
            children: [
              for (final f in _TaskFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      switch (f) {
                        _TaskFilter.all => 'All',
                        _TaskFilter.active => 'Active',
                        _TaskFilter.done => 'Done',
                      },
                    ),
                    selected: _filter == f,
                    onSelected: (v) =>
                        setState(() => _filter = v ? f : _TaskFilter.all),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Task>>(
            stream: scope.tasks.watchAll(),
            builder: (context, snap) {
              var tasks = snap.data ?? const <Task>[];
              tasks = switch (_filter) {
                _TaskFilter.all => tasks,
                _TaskFilter.active =>
                  tasks.where((t) => !t.completed).toList(),
                _TaskFilter.done => tasks.where((t) => t.completed).toList(),
              };
              if (tasks.isEmpty) {
                return EmptyState(
                  icon: Icons.check_box_outline_blank,
                  title: switch (_filter) {
                    _TaskFilter.active => 'No open tasks',
                    _TaskFilter.done => 'Nothing completed yet',
                    _ => 'No tasks yet',
                  },
                  hint: 'Tap + to add one.',
                );
              }
              return ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
                itemCount: tasks.length,
                itemBuilder: (context, i) {
                  final t = tasks[i];
                  return Dismissible(
                    key: ValueKey('t${t.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) async {
                      await scope.tasks.remove(t.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Task deleted')),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => context.push('/task/${t.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Checkbox(
                                value: t.completed,
                                onChanged: (_) =>
                                    scope.tasks.toggleCompleted(t.id),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            decoration: t.completed
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: t.completed
                                                ? c.onSurfaceVariant
                                                : c.onSurface,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color:
                                                AppTheme.priorityColor(c, t.priority),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _metaLabel(t),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                  color: c.onSurfaceVariant),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (t.category != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: StatusChip(
                                    status: 'upcoming',
                                    label: t.category!,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _metaLabel(Task t) {
    final bits = <String>[
      switch (t.priority) {
        3 => 'High priority',
        1 => 'Low priority',
        _ => 'Medium priority',
      },
    ];
    if (t.dueAt != null) {
      final due = DateTime.fromMillisecondsSinceEpoch(t.dueAt!);
      bits.add(t.completed
          ? 'Done'
          : 'Due ${DateUtils.relativeDue(due)} · ${DateUtils.formatTime(due)}');
    }
    return bits.join(' · ');
  }
}
