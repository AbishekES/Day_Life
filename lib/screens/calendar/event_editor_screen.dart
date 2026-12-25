import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

const _swatches = [
  0xFF22D3EE, // cyan
  0xFFCEBDFF, // purple
  0xFFFFB147, // amber
  0xFF45DFA4, // green
  0xFFFF6E93, // pink
  0xFF859397, // gray
];

/// `/event/new` or `/event/:id` (edit).
class EventEditorScreen extends StatefulWidget {
  const EventEditorScreen({super.key, this.eventId});

  final int? eventId;

  @override
  State<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends State<EventEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _location = TextEditingController();

  bool _allDay = false;
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now().add(const Duration(hours: 1));
  int _color = _swatches.first;

  @override
  void initState() {
    super.initState();
    if (widget.eventId != null) _load(widget.eventId!);
  }

  Future<void> _load(int id) async {
    final e = await context.read<DataScope>().events.get(id);
    if (!mounted) return;
    setState(() {
      _title.text = e.title;
      _location.text = e.location ?? '';
      _allDay = e.allDay;
      _start = DateTime.fromMillisecondsSinceEpoch(e.startAt);
      _end = DateTime.fromMillisecondsSinceEpoch(e.endAt);
      _color = e.color;
    });
  }

  Future<void> _pickStart() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (d == null) return;
    if (_allDay) {
      setState(() => _start = DateTime(d.year, d.month, d.day));
      return;
    }
    if (!mounted) return;
    final initialT = TimeOfDay.fromDateTime(_start);
    final t = await showTimePicker(context: context, initialTime: initialT);
    if (!mounted) return;
    setState(() {
      _start = DateTime(d.year, d.month, d.day, t?.hour ?? initialT.hour,
          t?.minute ?? initialT.minute);
      if (_end.isBefore(_start)) {
        _end = _start.add(const Duration(hours: 1));
      }
    });
  }

  Future<void> _pickEnd() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (d == null) return;
    if (_allDay) {
      setState(() => _end = DateTime(d.year, d.month, d.day));
      return;
    }
    if (!mounted) return;
    final initialT = TimeOfDay.fromDateTime(_end);
    final t = await showTimePicker(context: context, initialTime: initialT);
    if (!mounted) return;
    setState(() => _end = DateTime(d.year, d.month, d.day,
        t?.hour ?? initialT.hour, t?.minute ?? initialT.minute));
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    var start = _start;
    var end = _end;
    if (_allDay) {
      start = DateTime(start.year, start.month, start.day);
      end = DateTime(end.year, end.month, end.day)
          .add(const Duration(days: 1))
          .subtract(const Duration(milliseconds: 1));
    } else if (end.isBefore(start) || end == start) {
      end = start.add(const Duration(hours: 1));
    }
    final scope = context.read<DataScope>();
    if (widget.eventId == null) {
      await scope.events.create(
        title: _title.text.trim(),
        location: _location.text.trim().isEmpty
            ? null
            : _location.text.trim(),
        startAt: start,
        endAt: end,
        allDay: _allDay,
        color: _color,
      );
    } else {
      await scope.events.update(
        id: widget.eventId!,
        title: _title.text.trim(),
        location: _location.text.trim(),
        startAt: start,
        endAt: end,
        allDay: _allDay,
        color: _color,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(widget.eventId == null ? 'Event created' : 'Event updated')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.eventId == null ? 'New Event' : 'Edit Event'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    prefixIcon: Icon(Icons.event),
                  ),
                  maxLength: 120,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(
                    labelText: 'Location (optional)',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('All-day',
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                            ),
                            Switch(
                              value: _allDay,
                              onChanged: (v) => setState(() {
                                _allDay = v;
                                if (v) {
                                  _start = DateTime(_start.year, _start.month,
                                      _start.day);
                                  _end = DateTime(_end.year, _end.month, _end.day);
                                }
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'From · ${DateUtils.formatDateTime(_start)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: c.primary),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _pickStart,
                              icon: const Icon(Icons.date_range, size: 16),
                              label: const Text('Change'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'To · ${DateUtils.formatDateTime(_end)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: c.primary),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _pickEnd,
                              icon: const Icon(Icons.date_range, size: 16),
                              label: const Text('Change'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Color',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        ColorSwatches(
                          colors: _swatches,
                          value: _color,
                          onChanged: (v) => setState(() => _color = v),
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
                        onPressed: _save,
                        icon: const Icon(Icons.save),
                        label:
                            Text(widget.eventId == null ? 'Create Event' : 'Save'),
                      ),
                    ),
                    if (widget.eventId != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (!mounted) return;
                            context.read<DataScope>().events.remove(widget.eventId!);
                            if (!mounted) return;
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
