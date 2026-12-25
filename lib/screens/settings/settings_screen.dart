import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../state/auth_provider.dart';
import '../../state/data_scope.dart';
import '../../state/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/backup_codec.dart';
import '../../utils/date_utils.dart';
import '../../widgets/common.dart';

/// `/settings` — appearance, reminder defaults, account, data & sync,
/// danger zone.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final auth = context.watch<AuthProvider>();
    final scope = context.read<DataScope>();
    final theme = context.watch<ThemeProvider>();

    final snoozeOptions = const [5, 10, 15, 30];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        children: [
          GuestBanner(),
          // ---- Account ----
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    radius: 20,
                    backgroundColor: c.primaryContainer,
                    child: Text(
                      auth.displayName.isNotEmpty
                          ? auth.displayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          color: Color(0xFF00363E), fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(auth.isGuest || auth.userId == null
                      ? 'Guest session'
                      : auth.displayName),
                  subtitle: Text(
                    auth.email ?? 'Local demo data · not synced',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF8B9DA3)),
                  ),
                  trailing: StatusChip(
                    status: auth.isAuthenticated ? 'done' : 'pending',
                    label: auth.cloudEnabled
                        ? (auth.isGuest || auth.userId == null
                            ? 'Guest · local only'
                            : 'Cloud account')
                        : 'Offline build',
                  ),
                ),
                Divider(height: 1, color: c.outlineVariant),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            if (auth.isGuest || auth.userId == null) {
                              auth.exitGuestMode();
                            } else {
                              await auth.signOut();
                            }
                            if (!context.mounted) return;
                            context.go('/login');
                          },
                          icon: const Icon(Icons.logout, size: 18),
                          label: Text(auth.isGuest || auth.userId == null
                              ? 'Exit guest mode'
                              : 'Sign out'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ---- Appearance ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('Light'),
                          icon: Icon(Icons.light_mode)),
                      ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('Dark'),
                          icon: Icon(Icons.dark_mode)),
                      ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('System'),
                          icon: Icon(Icons.brightness_auto)),
                    ],
                    selected: {theme.mode},
                    onSelectionChanged: (sel) {
                      final mode = sel.first;
                      theme.setMode(mode);
                      scope.settings.set(SettingsRepository.keyThemeMode,
                          themeModeName(mode));
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ---- Reminder defaults ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reminders', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _IntDropdown(
                    label: 'Default snooze (minutes)',
                    options: snoozeOptions,
                    value: scope.settings,
                    keyName: SettingsRepository.keySnoozeMinutes,
                    fallback: 10,
                  ),
                  const SizedBox(height: 8),
                  _IntDropdown(
                    label: 'Missed grace period (minutes)',
                    options: snoozeOptions,
                    value: scope.settings,
                    keyName: SettingsRepository.keyGraceMinutes,
                    fallback: 15,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // ---- Data & sync ----
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    auth.cloudEnabled
                        ? Icons.cloud_sync
                        : Icons.cloud_off,
                    color: c.tertiary,
                  ),
                  title: const Text('Cloud sync'),
                  subtitle: Text(
                    auth.cloudEnabled
                        ? (scope.sync.lastSync == null
                            ? 'Connected · Supabase ready'
                            : 'Last sync ${DateUtils.formatDateTime(scope.sync.lastSync!)}')
                        : 'No cloud credentials in this build — everything runs locally.',
                  ),
                  trailing: auth.cloudEnabled
                      ? TextButton(
                          onPressed: () async {
                            await scope.sync.pushAll();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text('Sync: ${scope.sync.lastResult ?? "done"}')),
                              );
                            }
                          },
                          child: const Text('Sync now'),
                        )
                      : const Icon(Icons.local_offer, size: 16),
                ),
                Divider(height: 1, color: c.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.backup, color: Color(0xFF8B9DA3)),
                  title: const Text('Export backup'),
                  subtitle: const Text(
                      'Copies a full JSON snapshot (with checksum) to the clipboard'),
                  onTap: () async {
                    final tasks = await scope.tasks.getAll();
                    final routines = await scope.routines.getAll();
                    final reminders = await scope.reminders.getAll();
                    final events = await scope.events.getAll();
                    final allInstances = await scope.db.getAllRoutineInstances();
                    final snapshot = BackupCodec.encode(
                      scope.db,
                      tasks: tasks,
                      routines: routines,
                      instances: allInstances,
                      events: events,
                      reminders: reminders,
                    );
                    await Clipboard.setData(ClipboardData(text: snapshot));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Backup copied to clipboard')),
                      );
                    }
                  },
                ),
                Divider(height: 1, color: c.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.restore, color: Color(0xFF8B9DA3)),
                  title: const Text('Import backup'),
                  subtitle: const Text('Pastes a snapshot previously exported'),
                  onTap: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text == null || data!.text!.trim().isEmpty) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Clipboard is empty')),
                      );
                      return;
                    }
                    try {
                      await BackupCodec.decode(scope.db, data.text!);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Backup restored')),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Import failed: $e')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ---- Danger zone ----
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Color(0xFFFF6E93)),
                  title: const Text('Clear app data'),
                  subtitle: const Text(
                      'Deletes tasks, routines, events and reminders for this user'),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Clear all data?'),
                        content: const Text(
                            'This removes everything stored for this user on this device. This cannot be undone.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel')),
                          FilledButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Clear data')),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    await scope.db.clearAllData();
                    await scope.reminders.cancelAll();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All data cleared')),
                    );
                  },
                ),
                Divider(height: 1, color: c.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.replay, color: Color(0xFF8B9DA3)),
                  title: const Text('Replay onboarding'),
                  subtitle: const Text('Show the 4-page intro again'),
                  onTap: () async {
                    await scope.settings.setBool(
                        SettingsRepository.keyOnboardingDone, false);
                    if (!context.mounted) return;
                    context.go('/onboarding');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // ---- About ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.pageMargin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'DayLife V1 · offline-first daily planner.\n'
                    'Tasks, routines, calendar, timeline, reminders and statistics live in a local encrypted database; cloud sync (Supabase) activates when credentials are provided at build time. Language: English (more coming).',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: c.onSurfaceVariant, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A persisted integer preference row (dropdown of known options).
class _IntDropdown extends StatefulWidget {
  const _IntDropdown({
    required this.label,
    required this.options,
    required this.value,
    required this.keyName,
    required this.fallback,
  });

  final String label;
  final List<int> options;
  final SettingsRepository value;
  final String keyName;
  final int fallback;

  @override
  State<_IntDropdown> createState() => _IntDropdownState();
}

class _IntDropdownState extends State<_IntDropdown> {
  late Future<int?> _loaded;

  @override
  void initState() {
    super.initState();
    _loaded = widget.value
        .getInt(widget.keyName)
        .then((v) => v ?? widget.fallback);
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return FutureBuilder<int?>(
      future: _loaded,
      builder: (context, snap) {
        final v = snap.data ?? widget.fallback;
        return Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            DropdownButton<int>(
              value: widget.options.contains(v) ? v : widget.fallback,
              underline: const SizedBox.shrink(),
              dropdownColor: c.surfaceContainer,
              items: [
                for (final o in widget.options)
                  DropdownMenuItem(value: o, child: Text('$o')),
              ],
              onChanged: (nv) async {
                await widget.value.set(widget.keyName, '$nv');
                _loaded = widget.value.getInt(widget.keyName);
                setState(() {});
              },
            ),
          ],
        );
      },
    );
  }
}

String themeModeName(ThemeMode mode) => switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

ThemeMode themeModeOf(String? name) => switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
