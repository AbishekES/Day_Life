import 'package:daylife/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/data_scope.dart';
import '../../data/settings_repository.dart';
import '../../theme/app_theme.dart';

class _Page {
  const _Page(this.icon, this.heading, this.body, this.mock);

  final IconData icon;
  final String heading;
  final String body;
  final List<(String, String, IconData)> mock;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = const <_Page>[
    _Page(
      Icons.view_timeline,
      'Plan your day',
      'Structure your entire day, not just a checklist. Combine wake-up alarms, reusable routines, and time-blocked tasks on one calm daily timeline.',
      [
        ('06:30', 'Wake-up alarm & hydrate', Icons.check_circle),
        ('07:00', 'Deep work sprint', Icons.play_circle),
        ('07:30', 'Review daily priorities', Icons.schedule),
      ],
    ),
    _Page(
      Icons.alarm,
      'Alarms that never miss',
      'Exact local alarms run on-device, even with no connection. Missed alarms recover after reboot, with a built-in snooze and grace period.',
      [
        ('06:30', 'Morning Wake-Up', Icons.alarm),
        ('15m', 'Advance reminder', Icons.notifications_active),
        ('10m', 'Snooze (max 3)', Icons.snooze),
      ],
    ),
    _Page(
      Icons.bar_chart,
      'Track your progress',
      'See completion rates, day streaks, and weekly consistency at a glance — so habits become visible and stay motivated.',
      [
        ('82%', 'Completion', Icons.verified),
        ('5d', 'Current streak', Icons.local_fire_department),
        ('88%', 'Routine consistency', Icons.trending_up),
      ],
    ),
    _Page(
      Icons.cloud_off,
      'Offline first, synced when ready',
      'Everything is stored in private local SQLite on this device. Sign in any time to back up your schedule across devices — your local data is carried over automatically.',
      [
        ('Local', 'SQLite database', Icons.storage),
        ('Guest', 'Start without an account', Icons.person_outline),
        ('Cloud', 'Supabase sync', Icons.cloud),
      ],
    ),
  ];
  int _index = 0;

  Future<void> _finish() async {
    final scope = context.read<DataScope>();
    await scope.settings.setBool(
      SettingsRepository.keyOnboardingDone,
      true,
    );
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final page = _pages[_index];
    final last = _index == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Column(
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFF22D3EE),
                    child: Icon(Icons.calendar_month, size: 20, color: Color(0xFF00363E)),
                  ),
                  const SizedBox(width: 8),
                  Text('DayLife', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  TextButton(onPressed: _finish, child: const Text('Skip')),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: PageView.builder(
                  controller: PageController(),
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: _pages.length,
                  itemBuilder: (context, i) {
                    final p = _pages[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.primaryContainer.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: c.primaryContainer.withValues(alpha: 0.6)),
                          ),
                          child: Icon(p.icon, size: 44, color: c.primary),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          p.heading,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          p.body,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: c.onSurfaceVariant),
                        ),
                        const SizedBox(height: 32),
                        // Design-mock schedule card.
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: c.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(AppTheme.cornerLg),
                            border: Border.all(color: c.outlineVariant),
                          ),
                          child: Column(
                            children: [
                              for (final (time, label, icon) in p.mock)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 44,
                                        child: Text(
                                          time,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(color: c.primary),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
                                      ),
                                      Icon(icon, color: c.onSurfaceVariant, size: 20),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _index ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _index ? c.primary : c.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: () => setState(() => _index++),
                      child: const Text('Next'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: _finish,
                      icon: const Icon(Icons.check),
                      label: const Text('Get Started'),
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
