import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

/// Add or edit a routine: `/routine/new` or `/routine/:id`.
class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({super.key, this.routineId});

  final int? routineId;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _note = TextEditingController();

  String _icon = 'star';
  String _scheduleType = 'daily';
  final Set<int> _weeklyDays = {};
  int _monthlyDay = 1;
  int _time = 8 * 60;
  bool _enabled = true;

  @override
  void initState() {
    super.initState();
    _time = _defaultTimeFor(_scheduleType);
    if (widget.routineId != null) _load(widget.routineId!);
  }

  int _defaultTimeFor(String type) => switch (type) {
        'night' => 21 * 60 + 30,
        'study' => 17 * 60,
        'workout' => 18 * 60,
        _ => 8 * 60,
      };

  Future<void> _load(int id) async {
    final r = await context.read<DataScope>().routines.get(id);
    if (!mounted) return;
    setState(() {
      _name.text = r.name;
      _icon = r.icon;
      _scheduleType = r.scheduleType;
      _note.text = r.note ?? '';
      _enabled = r.enabled;
      _time = r.timeOfDay;
      if (r.scheduleType == 'weekly') {
        _weeklyDays.addAll(
          r.daysOfWeek
              .split(',')
              .where((e) => e.trim().isNotEmpty)
              .map(int.tryParse)
              .whereType<int>(),
        );
      } else if (r.scheduleType == 'monthly') {
        _monthlyDay = int.tryParse(r.daysOfWeek.trim()) ?? 1;
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(DateTime(1970, 1, 1)
          .add(Duration(minutes: _time))),
    );
    if (t == null) return;
    setState(() => _time = t.hour * 60 + t.minute);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final scope = context.read<DataScope>();
    List<int> days;
    switch (_scheduleType) {
      case 'weekly':
        days = _weeklyDays.toList()..sort();
      case 'monthly':
        days = [_monthlyDay];
      default:
        days = const [];
    }

    if (widget.routineId == null) {
      final id = await scope.routines.create(
        name: _name.text.trim(),
        icon: _icon,
        scheduleType: _scheduleType,
        days: days,
        timeOfDay: _time,
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        enabled: _enabled,
      );
      // Create the reminder instance for today if today matches the schedule.
      final created = await scope.routines.get(id);
      await scope.routines.ensureInstanceFor(created, DateUtils.compactToday());
    } else {
      await scope.routines.update(
        id: widget.routineId!,
        name: _name.text.trim(),
        icon: _icon,
        scheduleType: _scheduleType,
        days: days,
        timeOfDay: _time,
        note: _note.text.trim(),
        enabled: _enabled,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(widget.routineId == null ? 'Routine created' : 'Routine updated')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final weekLabels = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.routineId == null ? 'New Routine' : 'Edit Routine'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Routine name',
                    prefixIcon: Icon(Icons.self_improvement),
                  ),
                  maxLength: 80,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                // ---- Type presets ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Type',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final p in RoutinePreset.all)
                              ChoiceChip(
                                avatar: Icon(
                                  iconFor(p.icon),
                                  size: 16,
                                  color: _icon == p.icon ? c.primary : null,
                                ),
                                label: Text(p.label),
                                selected: _icon == p.icon,
                                onSelected: (v) {
                                  if (!v) return;
                                  setState(() {
                                    _icon = p.icon;
                                    _time = p.defaultMinutes;
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ---- Schedule ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Schedule',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'daily', label: Text('Daily')),
                            ButtonSegment(
                                value: 'weekly', label: Text('Weekly')),
                            ButtonSegment(
                                value: 'monthly', label: Text('Monthly')),
                          ],
                          selected: {_scheduleType},
                          onSelectionChanged: (s) => setState(() {
                            _scheduleType = s.first;
                            _weeklyDays.clear();
                            _monthlyDay = 1;
                            _time = _defaultTimeFor(_scheduleType);
                          }),
                        ),
                        const SizedBox(height: 12),
                        if (_scheduleType == 'weekly')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (var i = 0; i < 7; i++)
                                ChoiceChip(
                                  label: Text(weekLabels[i]),
                                  selected:
                                      _weeklyDays.contains(DateUtils.weekDays[i]),
                                  onSelected: (v) {
                                    setState(() {
                                      final day = DateUtils.weekDays[i];
                                      if (v) {
                                        _weeklyDays.add(day);
                                      } else {
                                        _weeklyDays.remove(day);
                                      }
                                    });
                                  },
                                ),
                            ],
                          ),
                        if (_scheduleType == 'weekly' &&
                            _weeklyDays.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Select at least one day.',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.error),
                            ),
                          ),
                        if (_scheduleType == 'monthly')
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  initialValue: _monthlyDay,
                                  decoration: const InputDecoration(
                                      labelText: 'Day of month'),
                                  items: [
                                    for (var d = 1; d <= 31; d++)
                                      DropdownMenuItem(value: d, child: Text('Day $d')),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _monthlyDay = v ?? 1),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Time · ${DateUtils.minutesToTime(_time)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: c.primary),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _pickTime,
                              icon: const Icon(Icons.access_time, size: 16),
                              label: const Text('Change'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.notifications_active, size: 16,
                                color: c.tertiary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'An in-app reminder is scheduled automatically at this time.',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: c.onSurfaceVariant),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ---- Notes + enabled ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _note,
                          decoration: const InputDecoration(
                            labelText: 'Notes (optional)',
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                                _enabled ? Icons.toggle_on : Icons.toggle_off,
                                size: 18,
                                color: _enabled ? c.success : c.onSurfaceVariant),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(
                              _enabled ? 'Routine is active' : 'Routine is paused',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall,
                            )),
                            Switch(
                              value: _enabled,
                              onChanged: (v) =>
                                  setState(() => _enabled = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: (_scheduleType == 'weekly' &&
                                _weeklyDays.isEmpty)
                            ? null
                            : _save,
                        icon: const Icon(Icons.save),
                        label: Text(widget.routineId == null
                            ? 'Create Routine'
                            : 'Save Changes'),
                      ),
                    ),
                    if (widget.routineId != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await context
                                .read<DataScope>()
                                .routines
                                .remove(widget.routineId!);
                            if (!context.mounted) return;
                            context.pop();
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
