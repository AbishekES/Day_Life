import 'package:flutter/material.dart' hide DateUtils;
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';

/// Full-screen alarm ringing overlay. Wraps [child] and, when an unfired
/// reminder has come due within its grace period, replaces the screen with
/// the ringing UI until dismissed or snoozed.
class AlarmGate extends StatefulWidget {
  const AlarmGate({super.key, required this.child});

  final Widget child;

  @override
  State<AlarmGate> createState() => _AlarmGateState();
}

class _AlarmGateState extends State<AlarmGate> with WidgetsBindingObserver {
  Reminder? _ringing;
  final Set<int> _handled = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _recheck();
  }

  void _recheck() {
    final scope = context.read<DataScope>();
    if (!scope.isOpen) return;
    scope.reminders.getAll().then((reminders) {
      if (!mounted) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      final graceMs = 15 * 60 * 1000;
      final overdue = reminders
          .where((r) => !r.fired && r.fireAt <= now && !_handled.contains(r.id))
          .toList()
        ..sort((a, b) => a.fireAt.compareTo(b.fireAt));
      if (overdue.isEmpty) return;
      final oldest = overdue.first;
      final age = now - oldest.fireAt;
      if (age > graceMs) {
        scope.reminders.markFired(oldest.id);
        _handled.add(oldest.id);
        return;
      }
      setState(() => _ringing = oldest);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_ringing == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _recheck());
      return widget.child;
    }
    return _AlarmRingingScreen(
      reminder: _ringing!,
      onDismiss: () async {
        final scope = context.read<DataScope>();
        await scope.reminders.markFired(_ringing!.id);
        _handled.add(_ringing!.id);
        setState(() => _ringing = null);
      },
      onSnooze: () async {
        final scope = context.read<DataScope>();
        final snooze = await scope.settings.getInt(SettingsRepository.keySnoozeMinutes) ?? 10;
        await scope.reminders.reschedule(
          _ringing!.id,
          DateTime.now().add(Duration(minutes: snooze)),
        );
        _handled.add(_ringing!.id);
        setState(() => _ringing = null);
      },
    );
  }
}

class _AlarmRingingScreen extends StatelessWidget {
  const _AlarmRingingScreen({
    required this.reminder,
    required this.onDismiss,
    required this.onSnooze,
  });

  final Reminder reminder;
  final VoidCallback onDismiss;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final when = DateTime.fromMillisecondsSinceEpoch(reminder.fireAt);
    final isAlarm = reminder.channel == 'alarms';
    return Material(
      color: const Color(0xFF0E151B),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isAlarm ? Icons.alarm : Icons.notifications,
                size: 96,
                color: const Color(0xFFCEBDFF),
              ),
              const SizedBox(height: 24),
              Text(
                reminder.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                DateUtils.formatTime(when),
                style: const TextStyle(
                  color: Color(0xFFCEBDFF),
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isAlarm ? 'Alarm' : 'Reminder',
                style: const TextStyle(
                  color: Color(0xFF859397),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 64),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFCEBDFF)),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: onSnooze,
                      child: const Text('Snooze 10m'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFCEBDFF),
                        foregroundColor: const Color(0xFF00363E),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: onDismiss,
                      child: const Text('Dismiss'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
