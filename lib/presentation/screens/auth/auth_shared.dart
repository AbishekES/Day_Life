import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';

abstract final class AuthColors {
  static const black = Color(0xff090b0e);
  static const panel = Color(0xff11161d);
  static const card = Color(0xff151d26);
  static const line = Color(0xff263544);
  static const ink = Color(0xfff2f7fc);
  static const muted = Color(0xffafbfce);
  static const blue = Color(0xffa6ddff);
  static const shadowInk = Color(0xff091521);
}

TextStyle _displayStyle(double size) => TextStyle(
  fontSize: size,
  color: AuthColors.ink,
  fontWeight: FontWeight.w800,
  height: 1.04,
  letterSpacing: -size * .055,
);

class AuthEntryLayout extends StatelessWidget {
  const AuthEntryLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.black,
      appBar: AppBar(
        backgroundColor: AuthColors.black,
        foregroundColor: AuthColors.ink,
        surfaceTintColor: Colors.transparent,
        title: const _AuthWordmark(),
        actions: [
          TextButton(
            onPressed: () => context.go(RouteNames.home),
            child: const Text('Open planner'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 790;
            final short =
                constraints.maxHeight < 650 ||
                constraints.maxWidth > constraints.maxHeight;
            const verticalPadding = 14.0;
            const bottomPadding = 24.0;
            final horizontalPadding = constraints.maxWidth < 600 ? 20.0 : 24.0;
            final artworkHeight = (constraints.maxHeight * .64)
                .clamp(240.0, 420.0)
                .toDouble();

            return Center(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  verticalPadding,
                  horizontalPadding,
                  bottomPadding,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - verticalPadding - bottomPadding,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1100 : 500),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 6,
                                child: AuthOrbitalPanel(
                                  height: artworkHeight,
                                  title: title,
                                  subtitle: subtitle,
                                ),
                              ),
                              const SizedBox(width: 32),
                              Expanded(flex: 5, child: child),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AuthBrandHeader(
                                title: title,
                                subtitle: subtitle,
                                compact: short,
                              ),
                              SizedBox(height: short ? 18 : 28),
                              child,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.compact,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AuthEntrance(
      delay: 0,
      child: Column(
        children: [
          const _AuthDayMark(size: 54, flat: true),
          SizedBox(height: compact ? 10 : 14),
          Text(
            title,
            style: _displayStyle(compact ? 34 : 40),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: compact ? 6 : 8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AuthColors.muted,
              fontSize: 15,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class AuthOrbitalPanel extends StatelessWidget {
  const AuthOrbitalPanel({
    super.key,
    required this.height,
    required this.title,
    required this.subtitle,
  });

  final double height;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xff263e54)),
        gradient: const RadialGradient(
          radius: .78,
          colors: [Color(0xff193a54), Color(0xff101e2e), AuthColors.black],
          stops: [0, .57, 1],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _OrbitPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _AuthDayMark(size: 112),
                const SizedBox(height: 32),
                Text(
                  title,
                  style: _displayStyle(34),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                      color: AuthColors.muted,
                      fontSize: 16,
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            top: 16,
            left: 18,
            right: 18,
            child: Row(
              children: [
                Icon(Icons.circle, color: AuthColors.blue, size: 6),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'DAYLIFE / DAILY PLANNER',
                    style: TextStyle(
                      color: AuthColors.blue,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Text(
                  'DL—01',
                  style: TextStyle(
                    color: AuthColors.blue,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            bottom: 14,
            right: 16,
            child: Text(
              'PLAN · DO · REFLECT',
              style: TextStyle(
                color: AuthColors.blue,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child, required this.compact});

  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AuthEntrance(
      delay: 80,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500),
        padding: EdgeInsets.all(compact ? 16 : 22),
        decoration: BoxDecoration(
          color: AuthColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AuthColors.line),
        ),
        child: child,
      ),
    );
  }
}

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: AuthColors.panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _focused ? AuthColors.blue : AuthColors.line,
          width: _focused ? 1.5 : 1,
        ),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: AuthColors.blue.withValues(alpha: .07),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: TextField(
        focusNode: _focusNode,
        keyboardType: widget.keyboardType,
        obscureText: widget.obscureText,
        textInputAction: TextInputAction.next,
        style: const TextStyle(color: AuthColors.ink),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, size: 20, color: AuthColors.muted),
          labelStyle: const TextStyle(color: AuthColors.muted),
          hintStyle: const TextStyle(color: AuthColors.muted),
          filled: true,
          fillColor: AuthColors.panel,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatefulWidget {
  const AuthPrimaryButton({super.key, required this.label});

  final String label;

  @override
  State<AuthPrimaryButton> createState() => _AuthPrimaryButtonState();
}

class _AuthPrimaryButtonState extends State<AuthPrimaryButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && !disableAnimations ? .985 : 1,
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              backgroundColor: AuthColors.blue,
              foregroundColor: AuthColors.shadowInk,
              disabledBackgroundColor: AuthColors.blue,
              disabledForegroundColor: AuthColors.shadowInk,
              minimumSize: const Size(48, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            child: Row(
              children: [
                Expanded(child: Text(widget.label)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AuthEntrance extends StatefulWidget {
  const AuthEntrance({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay;

  @override
  State<AuthEntrance> createState() => _AuthEntranceState();
}

class _AuthEntranceState extends State<AuthEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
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
    _slide = Tween<Offset>(
      begin: const Offset(0, .06),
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
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class _AuthWordmark extends StatelessWidget {
  const _AuthWordmark();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _AuthDayMark(size: 32, flat: true),
          const SizedBox(width: 9),
          Text.rich(
            TextSpan(
              style: _displayStyle(22),
              children: const [
                TextSpan(text: 'DayLife'),
                TextSpan(
                  text: '.',
                  style: TextStyle(color: AuthColors.blue),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthDayMark extends StatelessWidget {
  const _AuthDayMark({required this.size, this.flat = false});

  final double size;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .22),
      decoration: BoxDecoration(
        color: flat ? AuthColors.blue : null,
        gradient: flat
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff2a5677),
                  Color(0xff122539),
                  Color(0xff1d3d58),
                ],
              ),
        borderRadius: BorderRadius.circular(size * .25),
        border: flat ? null : Border.all(color: const Color(0xff729fbe)),
        boxShadow: flat
            ? null
            : const [
                BoxShadow(
                  color: Color(0x335fb8ff),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
      ),
      child: CustomPaint(
        painter: _MarkPainter(
          flat ? AuthColors.shadowInk : const Color(0xffdbf3ff),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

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
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.color != color;
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width * .4, size.height * .42);
    final paint = Paint()..color = const Color(0x148fcaff);

    for (var x = center.dx % 24; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = center.dy % 24; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    paint
      ..style = PaintingStyle.stroke
      ..color = const Color(0x3aa6ddff);
    for (final scale in [.52, .66, .82, .94, 1.08]) {
      canvas.drawCircle(center, radius * scale, paint);
    }
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.42);
    paint.color = const Color(0x78a6ddff);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radius * 2.48,
        height: radius * .56,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => false;
}
