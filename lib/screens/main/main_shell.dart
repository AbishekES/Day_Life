import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../database/app_database.dart' show Reminder;
import '../../data/settings_repository.dart';
import '../../state/auth_provider.dart';
import '../../state/data_scope.dart';
import '../../state/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../calendar/calendar_screen.dart';
import '../home/home_screen.dart';
import '../planner/planner_screen.dart';
import '../stats/stats_screen.dart';
import '../timeline/timeline_screen.dart';
import '../../screens/settings/settings_screen.dart' show themeModeOf;
import '../../widgets/common.dart' show paletteOf;

/// Waits until [DataScope] is open for the current identity, then shows the
/// shell. Handles sign-in / sign-out / guest switching transparently.
class DataGate extends StatefulWidget {
  const DataGate({super.key, required this.child});

  final Widget child;

  @override
  State<DataGate> createState() => _DataGateState();
}

class _DataGateState extends State<DataGate> {
  String _pendingFor = '';
  Future<void>? _pending;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final scope = context.watch<DataScope>();
    final wanted = auth.userId;
    if (wanted == null) {
      // Not signed in — stay on the splash; the router redirects to login.
      return const _SplashGate();
    }
    if (scope.isOpenFor(wanted)) {
      _pendingFor = wanted;
      _pending = null;
      return widget.child;
    }
    if (_pendingFor != wanted || _pending == null) {
      _pendingFor = wanted;
      _pending = scope.ensureOpen().then((_) {});
    }
    return const _SplashGate();
  }
}

class _SplashGate extends StatelessWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: c.primaryContainer,
              child: const Icon(Icons.calendar_month, size: 36, color: Color(0xFF00363E)),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Preparing your data…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 5-tab shell: Home, Planner, Calendar, Timeline, Stats.
/// Settings + Reminder Center are reached from the top bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyTheme());
  }

  Future<void> _applyTheme() async {
    final scope = context.read<DataScope>();
    final theme = context.read<ThemeProvider>();
    final v = await scope.settings.get(SettingsRepository.keyThemeMode);
    if (v != null) theme.setMode(themeModeOf(v));
  }

  static const _titles = ['Home', 'Planner', 'Calendar', 'Timeline', 'Stats'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          topBar(onSettings: () => context.go('/settings'), tab: _tab),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: [
                const HomeScreen(),
                const PlannerScreen(),
                const CalendarScreen(),
                const TimelineScreen(),
                const StatsScreen(),
              ],
            ),
          ),
          NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.checklist_outlined), label: 'Planner'),
              NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Calendar'),
              NavigationDestination(icon: Icon(Icons.view_timeline_outlined), label: 'Timeline'),
              NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Stats'),
            ],
          ),
        ],
      ),
    );
  }

  Widget topBar({required VoidCallback onSettings, required int tab}) {
    final c = paletteOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin, vertical: 6),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF22D3EE),
            child: Icon(Icons.calendar_month, size: 18, color: Color(0xFF00363E)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DayLife', style: Theme.of(context).textTheme.titleLarge),
                Row(
                  children: [
                    _OfflineChip(),
                    const SizedBox(width: 6),
                    Text(_titles[tab], style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          _NotificationButton(),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}

class _OfflineChip extends StatelessWidget {
  const _OfflineChip();

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.successContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: c.success.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off, size: 11, color: c.success),
          const SizedBox(width: 4),
          Text(
            'Offline Ready',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: c.success),
          ),
        ],
      ),
    );
  }
}

/// Notification icon with the number of unfired reminders, opens the
/// Reminder Center.
class _NotificationButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scope = context.watch<DataScope>();
    if (!scope.isOpen) return const SizedBox.shrink();
    return StreamBuilder<List<Reminder>>(
      stream: scope.db.watchReminders(),
      builder: (context, snapshot) {
        final count = snapshot.data?.where((r) => !r.fired).length ?? 0;
        return IconButton(
          tooltip: 'Reminders',
          onPressed: () => context.go('/reminders'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_outlined),
              if (count > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Badge(
                    label: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
