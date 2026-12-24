import 'package:flutter/material.dart' hide DateUtils;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../database/app_database.dart';
import '../../state/data_scope.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

/// Add or edit a task: `/task/new` or `/task/:id`.
class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({super.key, this.taskId});

  final int? taskId;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();

  bool _hasDue = false;
  DateTime _due = DateTime.now().add(const Duration(hours: 1));
  int _priority = 2;
  String? _category;

  // Task-attached reminder (optional).
  bool _withReminder = false;
  bool _reminderAfterSave = false;

  Task? _existing;

  @override
  void initState() {
    super.initState();
    if (widget.taskId != null) {
      _load(widget.taskId!);
    } else {
      _due = DateTime.now().add(const Duration(hours: 1)).toLocal();
    }
  }

  Future<void> _load(int id) async {
    final t = await context.read<DataScope>().tasks.get(id);
    if (!mounted) return;
    setState(() {
      _existing = t;
      _title.text = t.title;
      _description.text = t.description ?? '';
      _hasDue = t.dueAt != null;
      if (t.dueAt != null) {
        _due = DateTime.fromMillisecondsSinceEpoch(t.dueAt!);
      }
      _priority = t.priority;
      _category = t.category;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    final initialT = TimeOfDay.fromDateTime(_due);
    final time = await showTimePicker(context: context, initialTime: initialT);
    if (time == null) return;
    setState(() {
      _due = DateTime(picked.year, picked.month, picked.day,
          time.hour, time.minute);
      _hasDue = true;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final scope = context.read<DataScope>();
    final due = _hasDue ? _due : null;

    if (widget.taskId == null) {
      final id = await scope.tasks.create(
        title: _title.text.trim(),
        description: _description.text.trim().isEmpty
            ? null
            : _description.text.trim(),
        dueAt: due,
        priority: _priority,
        category: _category,
      );
      if (_withReminder) {
        final fireAt = _reminderAfterSave
            ? due!.add(const Duration(minutes: 15))
            : due;
        if (fireAt != null) {
          await scope.reminders.create(
            title: _title.text.trim(),
            fireAt: fireAt,
            taskId: id,
            channel: 'reminders',
          );
        }
      }
    } else {
      await scope.tasks.update(
        id: widget.taskId!,
        title: _title.text.trim(),
        description: _description.text.trim().isEmpty
            ? ''
            : _description.text.trim(),
        dueAt: due,
        priority: _priority,
        category: _category,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.taskId == null ? 'Task created' : 'Task updated')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.taskId == null ? 'New Task' : 'Edit Task'),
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
                    prefixIcon: Icon(Icons.check_box_outline_blank),
                  ),
                  maxLength: 120,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),
                // ---- Due date ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Due date',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            Switch(
                              value: _hasDue,
                              onChanged: (v) => setState(() => _hasDue = v),
                            ),
                          ],
                        ),
                        if (_hasDue) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                DateUtils.formatDateTime(_due),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: c.primary),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: _pickDue,
                                icon: const Icon(Icons.date_range, size: 16),
                                label: const Text('Change'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ---- Priority ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Priority',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(
                                value: 1,
                                label: Text('Low'),
                                icon: Icon(Icons.remove_circle_outline)),
                            ButtonSegment(
                                value: 2,
                                label: Text('Medium'),
                                icon: Icon(Icons.remove_circle)),
                            ButtonSegment(
                                value: 3,
                                label: Text('High'),
                                icon: Icon(Icons.add_circle_outline)),
                          ],
                          selected: {_priority},
                          onSelectionChanged: (s) =>
                              setState(() => _priority = s.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ---- Category ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Category',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final cat in taskCategories)
                              ChoiceChip(
                                label: Text(cat),
                                selected: _category == cat,
                                onSelected: (v) =>
                                    setState(() => _category = v ? cat : null),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ---- Reminder ----
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.notifications_outlined, size: 18,
                                color: c.tertiary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Reminder',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                            Switch(
                              value: _withReminder,
                              onChanged: (v) =>
                                  setState(() => _withReminder = v),
                            ),
                          ],
                        ),
                        if (_withReminder && !_hasDue)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Enable a due date first — the reminder fires when it is due.',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.onSurfaceVariant),
                            ),
                          ),
                        if (_withReminder && _hasDue) ...[
                          const SizedBox(height: 8),
                          RadioListTile<bool>(
                            title: const Text('Remind at due time'),
                            value: false,
                            groupValue: _reminderAfterSave,
                            onChanged: (v) =>
                                setState(() => _reminderAfterSave = v ?? false),
                          ),
                          RadioListTile<bool>(
                            title: const Text('Remind 15 minutes before'),
                            value: true,
                            groupValue: _reminderAfterSave,
                            onChanged: (v) =>
                                setState(() => _reminderAfterSave = v ?? false),
                          ),
                        ],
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
                        label: Text(
                            widget.taskId == null ? 'Create Task' : 'Save Changes'),
                      ),
                    ),
                    if (widget.taskId != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await context
                                .read<DataScope>()
                                .tasks
                                .remove(widget.taskId!);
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
