import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:rxdart/rxdart.dart';

import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  DateTime _day = DateUtils.startOfDay(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();
    final dayStart = _day.millisecondsSinceEpoch;
    final dayEnd = DateUtils.endOfDay(_day).millisecondsSinceEpoch;
    final isToday = DateUtils.startOfDay(DateTime.now()) == _day;

    // One combined stream: events + routines instances + tasks for the day.
    final combined = Rx.combineLatest<Object, List<Object>>([
      scope.events
          .watchRange(dayStart, dayEnd)
          .map((l) => l as List<Object>),
      scope.db.watchInstancesForDate(DateUtils.compactDate(_day)).map(
            (l) => l as List<Object>,
          ),
      scope.tasks.watchAll().map((l) => l as List<Object>),
    ], (events) => [
          events[0] as List<CalendarEvent>,
          events[1] as List<JoinedInstance>,
          events[2] as List<Task>,
        ]);

    return RefreshIndicator(
      onRefresh: () => scope.reminders.rescheduleAll(),
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          GuestBanner(),
          // ---- Day picker row ----
          Row(
            children: [
              IconButton(
                tooltip: 'Previous day',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(
                    () => _day = _day.subtract(const Duration(days: 1))),
              ),
              Expanded(
                child: Text(
                  _day.isAtSameMomentAs(DateUtils.startOfDay(DateTime.now()))
                      ? 'Today · ${DateUtils.formatDay(DateUtils.compactToday())}'
                      : DateUtils.formatDay(DateUtils.compactDate(_day)),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next day',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(
                    () => _day = _day.add(const Duration(days: 1))),
              ),
            ],
          ),
          // ---- Time axis ----
          Card(
            child: StreamBuilder<List<Object>>(
              stream: combined,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final events = snap.data![0] as List<CalendarEvent>;
                final instances = snap.data![1] as List<JoinedInstance>;
                final allTasks = snap.data![2] as List<Task>;

                final dayMs = dayStart;
                final hourMs = 3600 * 1000;
                final items = <_TimelineItem>[
                  for (final e in events)
                    _TimelineItem(
                      key: 'e${e.id}',
                      startMs: e.startAt,
                      endMs: _maxMs(e.endAt, e.startAt + hourMs ~/ 2),
                      title: e.title,
                      subtitle: e.allDay
                          ? 'All day'
                          : '${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(e.startAt))} – ${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(e.endAt))}',
                      color: e.color,
                      icon: Icons.event,
                      onTap: () => context.push('/event/${e.id}'),
                    ),
                  for (final i in instances)
                    _TimelineItem(
                      key: 'i${i.instance.id}',
                      startMs: dayMs + i.routine.timeOfDay * 60000,
                      endMs: dayMs + i.routine.timeOfDay * 60000 + hourMs ~/ 4,
                      title: i.routine.name,
                      subtitle:
                          '${DateUtils.minutesToTime(i.routine.timeOfDay)} · Routine',
                      color: i.instance.completed ? 0xFF45DFA4 : 0xFF8AEBFF,
                      icon: iconFor(i.routine.icon),
                      onTap: () =>
                          context.read<DataScope>().routines.toggleInstance(
                              i.instance.id),
                    ),
                  for (final t in allTasks)
                    if (t.dueAt != null &&
                        t.dueAt! >= dayMs &&
                        t.dueAt! <= dayEnd)
                      _TimelineItem(
                        key: 't${t.id}',
                        startMs: t.dueAt!,
                        endMs: t.dueAt! + hourMs ~/ 4,
                        title: t.title,
                        subtitle: t.completed
                            ? 'Done · ${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(t.dueAt!))}'
                            : 'Task · ${DateUtils.formatTime(DateTime.fromMillisecondsSinceEpoch(t.dueAt!))}',
                        color: t.completed ? 0xFF45DFA4 : 0xFFFFB147,
                        icon: t.completed ? Icons.check_circle : Icons.task,
                        onTap: () => context.push('/task/${t.id}'),
                      ),
                ]..sort((a, b) => a.startMs.compareTo(b.startMs));

                final nowMs = DateTime.now().millisecondsSinceEpoch;
                final showNowLine = isToday && nowMs >= dayMs && nowMs <= dayEnd;

                // 6 AM .. 11 PM hour rows.
                const firstHour = 6;
                const lastHour = 23;
                return Column(
                  children: [
                    for (var h = firstHour; h <= lastHour; h++)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 48,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                h.toString().padLeft(2, '0') + ':00',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: c.onSurfaceVariant),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Divider(height: 1, color: c.outlineVariant),
                                if (_itemsForHour(items, h, dayMs, hourMs)
                                    .isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 4),
                                    decoration: BoxDecoration(
                                      color: c.surfaceContainer,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      border: Border.all(
                                          color: c.outlineVariant),
                                    ),
                                    child: Column(
                                      children: [
                                        for (final item in _itemsForHour(
                                            items, h, dayMs, hourMs))
                                          ListTile(
                                            dense: true,
                                            onTap: item.onTap,
                                            leading: Icon(item.icon,
                                                size: 18, color: Color(item.color)),
                                            title: Text(
                                              item.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium,
                                            ),
                                            subtitle: Text(
                                              item.subtitle,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium
                                                  ?.copyWith(
                                                      color: c
                                                          .onSurfaceVariant),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                if (showNowLine &&
                                    nowMs >=
                                        dayMs + h * hourMs &&
                                    nowMs < dayMs + (h + 1) * hourMs)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: c.tertiary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        Expanded(
                                          child: Divider(
                                            color: c.tertiary,
                                            height: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<_TimelineItem> _itemsForHour(
      List<_TimelineItem> items, int hour, int dayMs, int hourMs) {
    final start = dayMs + hour * hourMs;
    final end = dayMs + (hour + 1) * hourMs;
    // Routines first (scheduled blocks), then everything else by start time.
    final result = items
        .where((i) => i.startMs >= start && i.startMs < end)
        .toList()
      ..sort((a, b) {
        final ar = a.key.startsWith('i') ? 0 : 1;
        final br = b.key.startsWith('i') ? 0 : 1;
        if (ar != br) return ar.compareTo(br);
        return a.startMs.compareTo(b.startMs);
      });
    return result;
  }
}

int _maxMs(int a, int b) => a > b ? a : b;

class _TimelineItem {
  const _TimelineItem({
    required this.key,
    required this.startMs,
    required this.endMs,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String key;
  final int startMs;
  final int endMs;
  final String title;
  final String subtitle;
  final int color;
  final IconData icon;
  final VoidCallback onTap;
}
