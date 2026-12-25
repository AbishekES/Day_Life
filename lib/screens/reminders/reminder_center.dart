import 'package:flutter/material.dart' hide DateUtils;
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../database/app_database.dart';
import '../../services/notification_service.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

/// `/reminders` — the Reminder Center (upcoming / missed / snoozed tabs plus
/// an alarm-adding flow).
class ReminderCenterScreen extends StatefulWidget {
  const ReminderCenterScreen({super.key});

  @override
  State<ReminderCenterScreen> createState() => _ReminderCenterScreenState();
}

class _ReminderCenterScreenState extends State<ReminderCenterScreen> {
  int _tab = 0;
  static const _tabs = ['Upcoming', 'Missed', 'History'];

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder Center'),
        actions: [
          IconButton(
            tooltip: 'New alarm',
            icon: const Icon(Icons.alarm_add),
            onPressed: () => _addAlarm(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          GuestBanner(),
          // ---- Sync & offline status card (design: "API Sync & Offline") ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.cloud_off, color: c.tertiary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          scope.auth.cloudEnabled
                              ? 'Cloud sync armed · alarms fire locally (offline-safe)'
                              : 'Offline mode · alarms fire on this device',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Advance reminder 15m · fires at scheduled time · reboot recovery on · snooze max 3',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: c.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ---- Tabs ----
          Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_tabs[i]),
                    selected: _tab == i,
                    onSelected: (v) => setState(() => _tab = v ? i : _tab),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // ---- List ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: StreamBuilder<List<Reminder>>(
                stream: scope.reminders.watchAll(),
                builder: (context, snap) {
                  final reminders = snap.data ?? const <Reminder>[];
                  final nowMs = DateTime.now().millisecondsSinceEpoch;
                  final list = switch (_tab) {
                    0 => reminders
                        .where((r) => !r.fired && r.fireAt >= nowMs)
                        .toList()
                      ..sort((a, b) => a.fireAt.compareTo(b.fireAt)),
                    1 => reminders
                        .where((r) => !r.fired && r.fireAt < nowMs)
                        .toList()
                      ..sort((a, b) => b.fireAt.compareTo(a.fireAt)),
                    _ => reminders
                        .where((r) => r.fired)
                        .toList()
                      ..sort((a, b) => b.fireAt.compareTo(a.fireAt)),
                  };

                  if (list.isEmpty) {
                    return EmptyState(
                      icon: Icons.notifications_none,
                      title: switch (_tab) {
                        0 => 'No upcoming reminders',
                        1 => 'Nothing missed',
                        _ => 'No history yet',
                      },
                      hint: _tab == 0
                          ? 'Tap “+” to schedule a new alarm or reminder.'
                          : null,
                    );
                  }
                  return Column(
                    children: [
                      for (final r in list)
                        _ReminderRow(reminder: r, missed: _tab == 1),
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

  Future<void> _addAlarm(BuildContext context) async {
    final scope = context.read<DataScope>();
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!context.mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (!context.mounted) return;
    final isAlarm = await _askChannel(context);
    if (!context.mounted) return;
    final titleCtrl = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New reminder'),
        content: TextField(
          controller: titleCtrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Label'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(titleCtrl.text),
              child: const Text('Save')),
        ],
      ),
    );
    if (!context.mounted) return;
    if (title == null || title.trim().isEmpty) return;

    final fireAt = DateTime(pickedDate!.year, pickedDate.month, pickedDate.day,
        pickedTime!.hour, pickedTime.minute);
    if (fireAt.isBefore(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pick a time in the future.')),
      );
      return;
    }
    await scope.reminders.create(
      title: title.trim(),
      fireAt: fireAt,
      channel: isAlarm
          ? NotificationService.alarmChannel
          : NotificationService.remindersChannel,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scheduled for ${DateUtils.formatDateTime(fireAt)}')),
    );
  }

  Future<bool> _askChannel(BuildContext context) async {
    final value = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Alarm or reminder?'),
        children: [
          RadioGroup<bool>(
            groupValue: null,
            onChanged: (v) => Navigator.of(context).pop(v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<bool>(
                  title: const Text('Alarm'),
                  subtitle: const Text('Loud wake-up channel, vibration on'),
                  value: true,
                ),
                RadioListTile<bool>(
                  title: const Text('Reminder'),
                  subtitle: const Text('Quiet notification channel'),
                  value: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return value ?? false;
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.reminder, this.missed = false});

  final Reminder reminder;
  final bool missed;

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final scope = context.read<DataScope>();
    final when =
        DateTime.fromMillisecondsSinceEpoch(reminder.fireAt);
    final isAlarm = reminder.channel == 'alarms';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor:
                (isAlarm ? c.tertiaryContainer : c.secondaryContainer)
                    .withValues(alpha: 0.3),
            child: Icon(
              isAlarm ? Icons.alarm : Icons.notifications,
              size: 18,
              color: isAlarm ? c.tertiary : c.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '${DateUtils.formatDateTime(when)} · ${isAlarm ? 'Alarm' : 'Reminder'}',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: c.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (missed) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: () async {
                // Snooze: push the configured default (10 min) from now.
                final snooze =
                    await scope.settings.getInt(SettingsRepository.keySnoozeMinutes) ??
                    10;
                await scope.reminders
                    .reschedule(reminder.id, DateTime.now().add(Duration(minutes: snooze)));
              },
              child: const Text('Snooze'),
            ),
            TextButton(
              onPressed: () => scope.reminders.markFired(reminder.id),
              child: const Text('Dismiss'),
            ),
          ] else ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await scope.reminders.remove(reminder.id);
                messenger.showSnackBar(
                    const SnackBar(content: Text('Reminder deleted')));
              },
            ),
          ],
        ],
      ),
    );
  }
}
