import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateUtils.startOfDay(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();
    final firstOfMonth = DateTime(_month.year, _month.month, 1);
    // Grid starts on Monday.
    final leadDays = (firstOfMonth.weekday + 5) % 7; // Mon=1 .. Sun=7
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final today = DateUtils.startOfDay(DateTime.now());
    final dayStart = _selected.millisecondsSinceEpoch;
    final dayEnd =
        DateUtils.endOfDay(_selected).millisecondsSinceEpoch;

    return RefreshIndicator(
      onRefresh: () => scope.reminders.rescheduleAll(),
      child: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          // ---- Month header + grid ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(
                            () => _month = DateTime(_month.year, _month.month - 1)),
                      ),
                      Expanded(
                        child: Text(
                          _month.toString().split(' ').take(2).join(' '),
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () =>
                            setState(() => _month = DateTime(_month.year, _month.month + 1)),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final label in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                        SizedBox(
                          width: 40,
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(color: c.onSurfaceVariant),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (var week = 0; week < 6; week++)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var col = 0; col < 7; col++)
                          Builder(
                            builder: (context) {
                              final dayNum = week * 7 + col - leadDays + 1;
                              final inMonth = dayNum >= 1 && dayNum <= daysInMonth;
                              final dt =
                                  inMonth ? DateTime(_month.year, _month.month, dayNum) : null;
                              final isToday =
                                  dt != null && DateUtils.startOfDay(dt) == today;
                              final isSelected =
                                  dt != null && DateUtils.startOfDay(dt) == _selected;
                              return SizedBox(
                                width: 44,
                                child: inMonth
                                    ? GestureDetector(
                                        onTap: () =>
                                            setState(() => _selected = dt!),
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? c.primaryContainer
                                                : null,
                                            shape: BoxShape.circle,
                                            border: isToday
                                                ? Border.all(color: c.primary, width: 1.5)
                                                : null,
                                          ),
                                          child: Text(
                                            '$dayNum',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  fontWeight: isToday || isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w400,
                                                  color: isSelected
                                                      ? c.onPrimaryContainer
                                                      : null,
                                                ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox(width: 44),
                              );
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ---- Selected day detail ----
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
                          'Events · ${DateUtils.formatDay(DateUtils.compactDate(_selected))}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/event/new'),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  StreamBuilder<List<CalendarEvent>>(
                    stream: scope.events.watchRange(dayStart, dayEnd),
                    builder: (context, snap) {
                      final events =
                          (snap.data ?? const <CalendarEvent>[])
                            ..sort((a, b) => a.startAt.compareTo(b.startAt));
                      if (events.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Text(
                              'No events on this day',
                              style: TextStyle(color: Color(0xFFBBC9CD)),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final e in events)
                            Dismissible(
                              key: ValueKey('e${e.id}'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) async {
                                final messenger = ScaffoldMessenger.of(context);
                                await scope.events.remove(e.id);
                                messenger.showSnackBar(
                                    const SnackBar(content: Text('Event deleted')));
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: Color(e.color),
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            e.title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                          ),
                                          Text(
                                            e.allDay
                                                ? 'All day'
                                                : _range(e),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                    color: c.onSurfaceVariant),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (e.location != null &&
                                        e.location!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: Icon(Icons.location_on,
                                            size: 14,
                                            color: c.onSurfaceVariant),
                                      ),
                                    IconButton(
                                      tooltip: 'Edit event',
                                      icon: const Icon(Icons.edit, size: 18),
                                      onPressed: () =>
                                          context.push('/event/${e.id}'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ---- Upcoming events (next 14 days) ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upcoming (next 14 days)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<CalendarEvent>>(
                    stream: scope.events.watchRange(dayStart,
                        dayStart + 14 * 24 * 60 * 60 * 1000),
                    builder: (context, snap) {
                      final events = (snap.data ?? const <CalendarEvent>[])
                        ..sort((a, b) => a.startAt.compareTo(b.startAt));
                      if (events.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'Nothing on the horizon.',
                            style: TextStyle(color: Color(0xFFBBC9CD)),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final e in events)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Color(e.color),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      e.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '${DateUtils.formatDay(DateUtils.compactDate(DateTime.fromMillisecondsSinceEpoch(e.startAt)))} · ${_range(e)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(color: c.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _range(CalendarEvent e) {
    final s = DateTime.fromMillisecondsSinceEpoch(e.startAt);
    final end = DateTime.fromMillisecondsSinceEpoch(e.endAt);
    return e.allDay
        ? 'All day'
        : '${DateUtils.formatTime(s)} – ${DateUtils.formatTime(end)}';
  }
}
