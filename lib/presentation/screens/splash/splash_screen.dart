// Splash Screen
// DayLife branding with animated loader, auto-navigates to Onboarding

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/constants/route_names.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _taglineController;
  late final AnimationController _loaderController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _loaderRotation;
  bool _animationsDisabled = false;
  bool _animationsStarted = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _loaderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _logoScale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );
    _logoFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));
    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeOut),
    );
    _taglineSlide =
        Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _taglineController,
            curve: Curves.easeOutCubic,
          ),
        );
    _loaderRotation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _loaderController, curve: Curves.linear));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsDisabled = MediaQuery.disableAnimationsOf(context);
    if (_animationsDisabled) {
      _logoController
        ..stop()
        ..value = 1;
      _taglineController
        ..stop()
        ..value = 1;
      _loaderController
        ..stop()
        ..value = 1;
    }
    if (!_animationsStarted) {
      _animationsStarted = true;
      _startAnimations();
    }
  }

  Future<void> _startAnimations() async {
    if (!_animationsDisabled) _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted && !_animationsDisabled) _taglineController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted && !_animationsDisabled) _loaderController.repeat();

    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      context.go(RouteNames.onboarding);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _taglineController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<DayLifeThemeExtension>()!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([_logoScale, _logoFade]),
              builder: (context, child) {
                return FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(scale: _logoScale, child: child),
                );
              },
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ext.primaryCyan.withValues(alpha: 0.3),
                      ext.primaryCyan.withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ext.primaryCyan.withValues(alpha: 0.4),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    size: 56,
                    color: ext.primaryCyan,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            AnimatedBuilder(
              animation: Listenable.merge([
                _logoFade,
                _taglineFade,
                _taglineSlide,
              ]),
              builder: (context, child) {
                return FadeTransition(
                  opacity: _taglineFade,
                  child: SlideTransition(position: _taglineSlide, child: child),
                );
              },
              child: Column(
                children: [
                  Text(
                    'DayLife',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Plan Your Day. Live Your Life.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      letterSpacing: 0.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            AnimatedBuilder(
              animation: _loaderRotation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _loaderRotation.value * 2 * 3.14159,
                  child: child,
                );
              },
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.dividerColor, width: 3),
                      ),
                    ),
                    CustomPaint(
                      size: const Size(40, 40),
                      painter: _LoaderArcPainter(
                        color: ext.primaryCyan,
                        strokeWidth: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoaderArcPainter extends CustomPainter {
  _LoaderArcPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -3.14159 / 2,
      3.14159 * 0.65,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
