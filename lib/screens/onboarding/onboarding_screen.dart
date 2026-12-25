import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../services/notification_service.dart';
import '../../state/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../theme/daylife_colors.dart';
import '../../widgets/common.dart';

/// First-launch intro: 4 pages matching the DayLife onboarding designs.
///
/// 1. Plan your day        2. Local alarms & voice
/// 3. Track progress       4. Wake-up & alarm permissions
///
/// Finishing (or skipping) persists `onboarding_done` and returns to the
/// router, which then shows Login (or Home when a session is restored).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _pageCount = 4;

  final PageController _controller = PageController();
  final NotificationService _notifications = NotificationService();

  int _index = 0;
  bool _requestingPermission = false;
  bool _notificationsGranted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) return;
    context.go('/');
  }

  void _next() {
    if (_index >= _pageCount - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _allowNotifications() async {
    if (_requestingPermission) return;
    setState(() => _requestingPermission = true);
    final granted = await _notifications.requestPermission();
    if (!mounted) return;
    setState(() {
      _requestingPermission = false;
      _notificationsGranted = granted;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final last = _index == _pageCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pageMargin,
            10,
            AppTheme.pageMargin,
            12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(c, last),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    _planPage(context, c),
                    _alarmsPage(context, c),
                    _progressPage(context, c),
                    _setupPage(context, c),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _dots(c),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _next,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(last ? 'Get Started' : 'Next'),
                    const SizedBox(width: 8),
                    Icon(last ? Icons.check : Icons.arrow_forward, size: 19),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Chrome
  // ---------------------------------------------------------------------------

  Widget _header(DayLifeColors c, bool last) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.asset(
            'assets/app_logo.png',
            width: 34,
            height: 34,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 34,
              height: 34,
              color: c.surfaceContainerHigh,
              child: Icon(Icons.hourglass_top_rounded,
                  size: 20, color: c.primaryContainer),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'DayLife',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        if (last)
          Text(
            '${_index + 1} / $_pageCount',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: c.onSurfaceVariant,
            ),
          )
        else
          TextButton(
            onPressed: _finish,
            style: TextButton.styleFrom(foregroundColor: c.onSurfaceVariant),
            child: const Text('Skip'),
          ),
      ],
    );
  }

  Widget _dots(DayLifeColors c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _pageCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _index ? 26 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == _index ? c.primary : c.outlineVariant,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Page layout helpers
  // ---------------------------------------------------------------------------

  Widget _pageBody({required bool center, required List<Widget> children}) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment:
                center ? MainAxisAlignment.center : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }

  TextStyle? _heading(TextTheme t) =>
      t.displaySmall?.copyWith(fontWeight: FontWeight.w700, height: 1.22);

  TextStyle? _body(DayLifeColors c, TextTheme t) => t.bodyMedium?.copyWith(
        fontSize: 14.5,
        height: 1.5,
        color: c.onSurfaceVariant,
      );

  TextStyle _eyebrow(Color color) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: color,
      );

  TextStyle _mutedMeta(DayLifeColors c) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: c.onSurfaceVariant,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  Widget _card(DayLifeColors c, {required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.cornerLg),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: child,
    );
  }

  Widget _circleIcon(IconData icon, Color bg, Color fg, {double size = 40}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.5, color: fg),
    );
  }

  // ---------------------------------------------------------------------------
  // Page 1 — Plan your day
  // ---------------------------------------------------------------------------

  Widget _planPage(BuildContext context, DayLifeColors c) {
    final t = Theme.of(context).textTheme;
    return _pageBody(
      center: true,
      children: [
        const SizedBox(height: 12),
        _card(
          c,
          child: Column(
            children: [
              Row(
                children: [
                  Text('MORNING ROUTINE', style: _eyebrow(c.primary)),
                  const Spacer(),
                  Text('06:30 – 07:45', style: _mutedMeta(c)),
                ],
              ),
              const SizedBox(height: 14),
              _scheduleRow(
                c,
                time: '06:30',
                label: 'Wake-up alarm & hydrate',
                icon: Icons.check_circle,
                iconColor: c.success,
                timeColor: c.onSurfaceVariant,
                borderColor: c.outlineVariant.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 8),
              _scheduleRow(
                c,
                time: '07:00',
                label: 'Deep work sprint',
                icon: Icons.play_circle_fill,
                iconColor: c.primaryContainer,
                timeColor: c.primary,
                borderColor: c.primary,
                highlighted: true,
              ),
              const SizedBox(height: 8),
              _scheduleRow(
                c,
                time: '07:30',
                label: 'Review daily priorities',
                icon: Icons.schedule,
                iconColor: c.tertiaryContainer,
                timeColor: c.onSurfaceVariant,
                borderColor: c.outlineVariant.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Structure your entire day, not just a checklist',
          style: _heading(t),
        ),
        const SizedBox(height: 10),
        Text(
          'Combine wake-up alarms, reusable routines, and time-blocked tasks on one calm daily timeline.',
          style: _body(c, t),
        ),
      ],
    );
  }

  Widget _scheduleRow(
    DayLifeColors c, {
    required String time,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color timeColor,
    required Color borderColor,
    bool highlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: highlighted
            ? c.primaryContainer.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: highlighted ? 1.2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: c.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: timeColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Page 2 — Local alarms & voice
  // ---------------------------------------------------------------------------

  Widget _alarmsPage(BuildContext context, DayLifeColors c) {
    final t = Theme.of(context).textTheme;
    return _pageBody(
      center: true,
      children: [
        const SizedBox(height: 12),
        _card(
          c,
          child: Column(
            children: [
              Row(
                children: [
                  Text('OFFLINE EXECUTION', style: _eyebrow(c.primary)),
                  const Spacer(),
                  Text('Exact Alarms', style: _eyebrow(c.success)),
                ],
              ),
              const SizedBox(height: 14),
              _featureRow(
                c,
                icon: Icons.alarm_on,
                iconBg: c.primaryContainer,
                iconFg: c.onPrimary,
                title: 'Design System Review',
                subtitle: '15m & 5m advance reminders',
              ),
              const SizedBox(height: 8),
              _featureRow(
                c,
                icon: Icons.mic,
                iconBg: c.secondaryContainer,
                iconFg: Colors.white,
                title: 'Quick Voice Command',
                subtitle: '"Add workout tomorrow at 6 PM"',
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Local alarms that fire even without internet',
          style: _heading(t),
        ),
        const SizedBox(height: 10),
        Text(
          'Stack advance reminders, snooze cleanly, and capture tasks hands-free with built-in voice commands.',
          style: _body(c, t),
        ),
      ],
    );
  }

  Widget _featureRow(
    DayLifeColors c, {
    required IconData icon,
    required Color iconBg,
    required Color iconFg,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          _circleIcon(icon, iconBg, iconFg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: c.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: c.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Page 3 — Track progress
  // ---------------------------------------------------------------------------

  Widget _progressPage(BuildContext context, DayLifeColors c) {
    final t = Theme.of(context).textTheme;
    return _pageBody(
      center: true,
      children: [
        const SizedBox(height: 12),
        _card(
          c,
          child: Column(
            children: [
              Row(
                children: [
                  Text('PROGRESS TRACKING', style: _eyebrow(c.primary)),
                  const Spacer(),
                  Text('82% avg', style: _eyebrow(c.success)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _statTile(c, '14d', 'Best streak', c.success),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _statTile(c, '88%', 'Routines', c.primary)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statTile(c, '18', 'Archived', c.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: c.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.history, size: 18, color: c.primaryContainer),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Full status & alarm history',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: c.onSurface,
                        ),
                      ),
                    ),
                    Text('Local', style: _mutedMeta(c)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'See what you completed, skipped, or missed',
          style: _heading(t),
        ),
        const SizedBox(height: 10),
        Text(
          'Keep a private local history of your habits and tasks—usable right away with or without an account.',
          style: _body(c, t),
        ),
      ],
    );
  }

  Widget _statTile(DayLifeColors c, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Page 4 — Wake-up & alarm permissions
  // ---------------------------------------------------------------------------

  Widget _setupPage(BuildContext context, DayLifeColors c) {
    final t = Theme.of(context).textTheme;
    return _pageBody(
      center: false,
      children: [
        const SizedBox(height: 18),
        Text(
          'Set your wake-up & alarm permissions',
          style: _heading(t),
        ),
        const SizedBox(height: 10),
        Text(
          'Allow exact alarms and notifications so your morning wake-up and task reminders fire reliably on time.',
          style: _body(c, t),
        ),
        const SizedBox(height: 24),
        _card(
          c,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _circleIcon(Icons.alarm, c.primaryContainer, c.onPrimary,
                  size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Wake-Up',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Mon – Fri · Gentle chime',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '06:30',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          c,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Exact Alarms',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Granted · Fires in Doze mode',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: c.success,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.check_circle, color: c.success, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          c,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: c.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _notificationsGranted
                          ? 'Granted · Reminders can fire'
                          : 'Required for advance reminders',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: _notificationsGranted
                            ? c.success
                            : c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (_notificationsGranted)
                Icon(Icons.check_circle, color: c.success, size: 22)
              else
                OutlinedButton(
                  onPressed:
                      _requestingPermission ? null : _allowNotifications,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.primary,
                    minimumSize: const Size(64, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    side: BorderSide(color: c.primary.withValues(alpha: 0.7)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: _requestingPermission
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.primary,
                          ),
                        )
                      : const Text('Allow'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
