import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';

abstract final class PlannerColors {
  static const background = Color(0xff090b0e);
  static const panel = Color(0xff11161d);
  static const card = Color(0xff151d26);
  static const line = Color(0xff263544);
  static const ink = Color(0xfff2f7fc);
  static const muted = Color(0xffafbfce);
  static const blue = Color(0xffa6ddff);
  static const shadowInk = Color(0xff091521);
  static const green = Color(0xff86dfb4);
  static const cyan = Color(0xff78dfe9);
  static const amber = Color(0xffffc986);
  static const pink = Color(0xffff9cad);
  static const purple = Color(0xffc7a6ff);
}

TextStyle plannerDisplayStyle(double size, {Color color = PlannerColors.ink}) =>
    TextStyle(
      fontSize: size,
      color: color,
      fontWeight: FontWeight.w800,
      height: 1.08,
      letterSpacing: -size * .045,
    );

class PlannerBrandTitle extends StatelessWidget {
  const PlannerBrandTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _PlannerDayMark(size: 30),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PlannerColors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlannerDayMark extends StatelessWidget {
  const _PlannerDayMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .2),
      decoration: BoxDecoration(
        color: PlannerColors.blue,
        borderRadius: BorderRadius.circular(size * .25),
      ),
      child: CustomPaint(painter: _PlannerMarkPainter(PlannerColors.shadowInk)),
    );
  }
}

class _PlannerMarkPainter extends CustomPainter {
  const _PlannerMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final path = Path();
    for (var index = 0; index < 32; index++) {
      final angle = index * math.pi / 16 - math.pi / 2;
      final distance = switch (index % 8) {
        0 => radius,
        4 => radius * .76,
        _ => radius * .34,
      };
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PlannerMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class PlannerAppShell extends StatelessWidget {
  const PlannerAppShell({
    super.key,
    required this.currentRoute,
    required this.child,
  });

  final String currentRoute;
  final Widget child;

  static const _routes = [
    RouteNames.home,
    RouteNames.timeline,
    RouteNames.calendar,
    RouteNames.stats,
  ];
  static const _labels = ['Home', 'Timeline', 'Calendar', 'Stats'];
  static const _icons = [
    Icons.home_outlined,
    Icons.view_timeline_outlined,
    Icons.calendar_month_outlined,
    Icons.bar_chart_rounded,
  ];

  int get _selectedIndex {
    final index = _routes.indexOf(currentRoute);
    return index < 0 ? 0 : index;
  }

  String get _title => switch (currentRoute) {
    RouteNames.timeline => 'Timeline',
    RouteNames.calendar => 'Calendar',
    RouteNames.stats => 'Stats',
    _ => 'DayLife',
  };

  void _navigate(BuildContext context, int index) {
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;

    return Scaffold(
      backgroundColor: PlannerColors.background,
      appBar: AppBar(
        backgroundColor: PlannerColors.background,
        foregroundColor: PlannerColors.ink,
        surfaceTintColor: Colors.transparent,
        title: PlannerBrandTitle(title: _title),
        actions: [
          IconButton(
            tooltip: 'Open routine planner',
            onPressed: () => context.go(RouteNames.planner),
            icon: const Icon(Icons.add_task_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.go(RouteNames.settings),
            icon: const Icon(Icons.tune_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 4, right: 12),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Color(0xff1d3d58),
              child: Text(
                'A',
                style: TextStyle(
                  color: PlannerColors.blue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Row(
          children: [
            if (wide) ...[
              NavigationRail(
                backgroundColor: PlannerColors.background,
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) => _navigate(context, index),
                labelType: NavigationRailLabelType.all,
                useIndicator: true,
                indicatorColor: PlannerColors.blue.withValues(alpha: .16),
                selectedIconTheme: const IconThemeData(
                  color: PlannerColors.blue,
                ),
                unselectedIconTheme: const IconThemeData(
                  color: PlannerColors.muted,
                ),
                selectedLabelTextStyle: const TextStyle(
                  color: PlannerColors.blue,
                  fontSize: 11,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: PlannerColors.muted,
                  fontSize: 11,
                ),
                destinations: List.generate(
                  _routes.length,
                  (index) => NavigationRailDestination(
                    icon: Icon(_icons[index]),
                    label: Text(_labels[index]),
                  ),
                ),
              ),
              const VerticalDivider(
                width: 1,
                thickness: 1,
                color: PlannerColors.line,
              ),
            ],
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  wide ? 28 : 16,
                  12,
                  wide ? 28 : 16,
                  28,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              backgroundColor: PlannerColors.panel,
              indicatorColor: PlannerColors.blue.withValues(alpha: .16),
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => _navigate(context, index),
              destinations: List.generate(
                _routes.length,
                (index) => NavigationDestination(
                  icon: Icon(_icons[index]),
                  label: _labels[index],
                ),
              ),
            ),
    );
  }
}

class PlannerSecondaryShell extends StatelessWidget {
  const PlannerSecondaryShell({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlannerColors.background,
      appBar: AppBar(
        backgroundColor: PlannerColors.background,
        foregroundColor: PlannerColors.ink,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to home',
          onPressed: () => context.go(RouteNames.home),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: PlannerBrandTitle(title: title),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class PlannerCard extends StatelessWidget {
  const PlannerCard({
    super.key,
    required this.child,
    this.padding = 16,
    this.color = PlannerColors.card,
    this.gradient,
  });

  final Widget child;
  final double padding;
  final Color color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PlannerColors.line),
      ),
      child: child,
    );
  }
}

class PlannerEyebrow extends StatelessWidget {
  const PlannerEyebrow(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: PlannerColors.blue,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.15,
      ),
    );
  }
}

class PlannerSectionHeader extends StatelessWidget {
  const PlannerSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: PlannerColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: const TextStyle(color: PlannerColors.muted, fontSize: 13),
          ),
      ],
    );
  }
}

class PlannerEntrance extends StatefulWidget {
  const PlannerEntrance({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  State<PlannerEntrance> createState() => _PlannerEntranceState();
}

class _PlannerEntranceState extends State<PlannerEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _offset = Tween<Offset>(
      begin: const Offset(0, .035),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.duration = Duration.zero;
      _controller.value = 1;
    } else if (!_scheduled) {
      _scheduled = true;
      Future<void>.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}

class PlannerPress extends StatefulWidget {
  const PlannerPress({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PlannerPress> createState() => _PlannerPressState();
}

class _PlannerPressState extends State<PlannerPress> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !disableAnimations ? .985 : 1,
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class PlannerWeekStrip extends StatelessWidget {
  const PlannerWeekStrip({super.key, this.selectedIndex = 3});

  final int selectedIndex;

  static const days = [
    ('MON', '16'),
    ('TUE', '17'),
    ('WED', '18'),
    ('THU', '19'),
    ('FRI', '20'),
    ('SAT', '21'),
    ('SUN', '22'),
  ];

  @override
  Widget build(BuildContext context) {
    return PlannerCard(
      padding: 8,
      child: Row(
        children: List.generate(days.length, (index) {
          final selected = index == selectedIndex;
          final foreground = selected
              ? PlannerColors.shadowInk
              : PlannerColors.ink;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                constraints: const BoxConstraints(minHeight: 60),
                decoration: BoxDecoration(
                  color: selected ? PlannerColors.blue : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      days[index].$1,
                      style: TextStyle(
                        color: selected ? foreground : PlannerColors.muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      days[index].$2,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? foreground : PlannerColors.cyan,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class PlannerStatusPill extends StatelessWidget {
  const PlannerStatusPill({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PlannerProgressBar extends StatelessWidget {
  const PlannerProgressBar({
    super.key,
    required this.value,
    this.color = PlannerColors.blue,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 7,
        backgroundColor: PlannerColors.line,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class PlannerMetricCard extends StatelessWidget {
  const PlannerMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PlannerCard(
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PlannerColors.muted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: plannerDisplayStyle(25, color: color)),
          const SizedBox(height: 4),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PlannerColors.muted,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class PlannerTaskRow extends StatelessWidget {
  const PlannerTaskRow({
    super.key,
    required this.time,
    required this.title,
    required this.detail,
    required this.status,
    required this.color,
    required this.icon,
    this.onTap,
  });

  final String time;
  final String title;
  final String detail;
  final String status;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = PlannerCard(
      padding: 12,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: PlannerColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    PlannerStatusPill(label: status, color: color),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    color: PlannerColors.muted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: PlannerColors.muted,
              size: 20,
            ),
          ],
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 58,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                time,
                style: const TextStyle(
                  color: PlannerColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: onTap == null
                ? card
                : PlannerPress(onTap: onTap!, child: card),
          ),
        ],
      ),
    );
  }
}
