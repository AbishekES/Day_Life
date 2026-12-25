import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';

/// Branded launch/splash screen.
///
/// Shown while [AuthProvider] restores the onboarding flag and any Supabase
/// session. It stays up for a short, fixed hold so the brand is visible, then
/// hands over to the router (which decides: onboarding → login → home).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const Color _bgDeep = Color(0xFF060E20);
  static const Color _bg = Color(0xFF0B1326);
  static const Color _cyan = Color(0xFF8AEBFF);
  static const Color _accent = Color(0xFF22D3EE);
  static const Color _text = Color(0xFFDAE2FD);
  static const Color _muted = Color(0xFFBBC9CD);

  late final AnimationController _intro;
  late final AnimationController _hold;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  bool _started = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _hold = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _advance();
      });
    _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
    _scale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(parent: _intro, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
      _hold.duration = const Duration(milliseconds: 350);
    } else {
      _intro.forward();
    }
    _hold.forward();
  }

  void _advance() {
    if (_navigated || !mounted) return;
    final auth = context.read<AuthProvider>();
    if (!auth.isInitialized) return;
    _navigated = true;
    context.go('/');
  }

  @override
  void dispose() {
    _intro.dispose();
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isInitialized && _hold.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _advance());
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _bg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_bgDeep, _bg],
                ),
              ),
            ),
            // Soft cyan glow behind the clock mark.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.12),
                  radius: 0.95,
                  colors: [Color(0x3322D3EE), Color(0x0022D3EE)],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: FadeTransition(
                        opacity: _fade,
                        child: ScaleTransition(
                          scale: _scale,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _LogoMark(),
                              const SizedBox(height: 30),
                              const Text(
                                'DayLife',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                  color: _text,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Plan. Focus. Track.',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.4,
                                  color: _cyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 42),
                    child: FadeTransition(
                      opacity: _fade,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _accent,
                              backgroundColor: Color(0x3322D3EE),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Preparing your day…',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: _muted, letterSpacing: 0.2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 124,
      height: 124,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0x5522D3EE), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x5522D3EE),
            blurRadius: 44,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/app_logo.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const ColoredBox(
          color: Color(0xFF131B2E),
          child: Icon(Icons.hourglass_top_rounded,
              size: 56, color: Color(0xFF22D3EE)),
        ),
      ),
    );
  }
}
