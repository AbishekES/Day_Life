import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/auth/auth_session_controller.dart';
import '../../widgets/planner/planner_ui.dart';

/// Restrained, premium dark palette for DayLife authentication screens.
abstract final class AuthPalette {
  static const canvas = Color(0xff070a0f);
  static const canvasDeep = Color(0xff0b111a);
  static const surface = Color(0xff0f1520);
  static const surfaceElevated = Color(0xff141c29);
  static const border = Color(0xff202d3f);
  static const borderStrong = Color(0xff2e4159);
  static const ink = Color(0xfff1f5fa);
  static const muted = Color(0xff94a6bc);
  static const subtle = Color(0xff6b7e96);
  static const accent = Color(0xff72d5ff);
  static const accentCyan = Color(0xff56e0e0);
  static const accentInk = Color(0xff06121d);
  static const error = Color(0xffff8da1);
  static const info = Color(0xff72d5ff);
}

class AuthEntryLayout extends StatelessWidget {
  const AuthEntryLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.authSession,
    this.errorMessage,
    this.onContinueAsGuest,
    this.sideTagline = 'Offline-first planning, built for clarity.',
  });

  final String title;
  final String subtitle;
  final Widget form;
  final AuthSessionController authSession;
  final String? errorMessage;
  final VoidCallback? onContinueAsGuest;
  final String sideTagline;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthPalette.canvas,
      body: Stack(
        children: [
          const Positioned.fill(child: _AuthBackdrop()),
          SafeArea(
            child: Column(
              children: [
                _AuthTopBar(showOfflineChip: !authSession.isFirebaseConfigured),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 820;
                      final compact =
                          constraints.maxHeight < 650 ||
                          (constraints.maxWidth > constraints.maxHeight &&
                              !wide);
                      final entry = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          form,
                          AuthSupportActions(
                            authSession: authSession,
                            errorMessage: errorMessage,
                            onContinueAsGuest: onContinueAsGuest,
                          ),
                        ],
                      );

                      return SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          wide ? 36 : 12,
                          compact ? 10 : 20,
                          wide ? 36 : 12,
                          compact ? 18 : 28,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(
                              0.0,
                              constraints.maxHeight - (compact ? 28.0 : 48.0),
                            ),
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: wide ? 1060 : 460,
                              ),
                              child: wide
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          flex: 11,
                                          child: _AuthBrandPanel(
                                            title: title,
                                            subtitle: subtitle,
                                            tagline: sideTagline,
                                            compact:
                                                constraints.maxHeight < 700,
                                          ),
                                        ),
                                        const SizedBox(width: 40),
                                        Expanded(flex: 10, child: entry),
                                      ],
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        PlannerEntrance(
                                          child: _AuthHeading(
                                            title: title,
                                            subtitle: subtitle,
                                            compact: compact,
                                          ),
                                        ),
                                        SizedBox(height: compact ? 16 : 26),
                                        entry,
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthTopBar extends StatelessWidget {
  const _AuthTopBar({required this.showOfflineChip});

  final bool showOfflineChip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          const PlannerBrandTitle(title: 'DayLife'),
          const Spacer(),
          if (showOfflineChip)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AuthPalette.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AuthPalette.border),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 13,
                    color: AuthPalette.muted,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Local mode',
                    style: TextStyle(
                      color: AuthPalette.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            const Text(
              'v1.0',
              style: TextStyle(
                color: AuthPalette.subtle,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
            ),
        ],
      ),
    );
  }
}

/// Restrained geometric grid + subtle top radial wash (no heavy glow).
class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AuthBackdropPainter(),
      child: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.75, -0.9),
            radius: 1.25,
            colors: [Color(0x20357CA5), Color(0x0A153147), Colors.transparent],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
      ),
    );
  }
}

class _AuthBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0x0B8BB4D9)
      ..strokeWidth = 0.8;

    const step = 48.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle horizon arc on top-right
    final arcPaint = Paint()
      ..color = const Color(0x1672D5FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      math.min(size.width, size.height) * 0.42,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AuthSupportActions extends StatelessWidget {
  const AuthSupportActions({
    super.key,
    required this.authSession,
    this.errorMessage,
    this.onContinueAsGuest,
  });

  final AuthSessionController authSession;
  final String? errorMessage;
  final VoidCallback? onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          AuthMessage(message: errorMessage!, isError: true),
        ],
        if (!authSession.isFirebaseConfigured &&
            authSession.configurationError != null) ...[
          const SizedBox(height: 12),
          AuthMessage(
            message:
                '${authSession.configurationError} Configure this platform '
                'with FlutterFire before using online sign-in.',
          ),
        ],
        if (AuthSessionController.guestModeEnabled &&
            onContinueAsGuest != null) ...[
          const SizedBox(height: 16),
          Semantics(
            button: true,
            label: 'Continue as Guest without creating an account',
            child: PlannerPress(
              child: OutlinedButton.icon(
                onPressed: onContinueAsGuest,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Continue as Guest'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuthPalette.accent,
                  backgroundColor: AuthPalette.surface.withValues(alpha: 0.65),
                  side: const BorderSide(color: AuthPalette.borderStrong),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Guest Mode is an explicit, local UI-inspection session. '
            'No account is created or data synced.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AuthPalette.subtle,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class AuthMessage extends StatelessWidget {
  const AuthMessage({super.key, required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AuthPalette.error : AuthPalette.info;
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.info_outline_rounded;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontSize: 12.5, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Email or password is incorrect.',
      'email-already-in-use' => 'An account already uses this email.',
      'weak-password' => 'Choose a stronger password.',
      'invalid-email' => 'Enter a valid email address.',
      'too-many-requests' => 'Too many attempts. Try again shortly.',
      'account-exists-with-different-credential' =>
        'This email uses another sign-in method.',
      'operation-not-allowed' =>
        'This sign-in method is not enabled for the Firebase project.',
      'invalid-phone-number' => 'Enter a phone number in international format.',
      'invalid-verification-code' => 'That verification code is incorrect.',
      'quota-exceeded' => 'SMS quota exceeded. Try again later.',
      _ => error.message ?? 'Authentication failed (${error.code}).',
    };
  }
  if (error is StateError) return error.message;
  if (error is UnsupportedError) {
    return error.message ?? 'This sign-in method is unavailable.';
  }
  return 'Could not complete sign-in. Please check your connection and try again.';
}

class _AuthBrandPanel extends StatelessWidget {
  const _AuthBrandPanel({
    required this.title,
    required this.subtitle,
    required this.tagline,
    required this.compact,
  });

  final String title;
  final String subtitle;
  final String tagline;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return PlannerEntrance(
      child: Container(
        padding: EdgeInsets.all(compact ? 28 : 38),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AuthPalette.border),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff0d1522), Color(0xff0f1e30), Color(0xff0b121c)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AuthPalette.accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AuthPalette.accent.withValues(alpha: 0.25),
                ),
              ),
              child: const Text(
                'PLAN  ·  EXECUTE  ·  TRACK',
                style: TextStyle(
                  color: AuthPalette.accent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ),
            SizedBox(height: compact ? 24 : 34),
            Text(
              title,
              style: TextStyle(
                color: AuthPalette.ink,
                fontSize: compact ? 36 : 46,
                fontWeight: FontWeight.w800,
                height: 1.06,
                letterSpacing: -1.6,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              subtitle,
              style: const TextStyle(
                color: AuthPalette.muted,
                fontSize: 15.5,
                height: 1.55,
              ),
            ),
            SizedBox(height: compact ? 24 : 34),
            Container(height: 1, color: AuthPalette.border),
            SizedBox(height: compact ? 18 : 24),
            const _BrandPillarRow(
              icon: Icons.view_timeline_outlined,
              label: 'Planning',
              detail: 'Daily schedule, routines & calendar views',
            ),
            const SizedBox(height: 14),
            const _BrandPillarRow(
              icon: Icons.notifications_active_outlined,
              label: 'Execution',
              detail: 'Offline-first reminders & exact alarms',
            ),
            const SizedBox(height: 14),
            const _BrandPillarRow(
              icon: Icons.insights_outlined,
              label: 'Tracking',
              detail: 'Task statuses, history & progress stats',
            ),
            SizedBox(height: compact ? 22 : 30),
            Text(
              'Plan Your Day. Live Your Life. — $tagline',
              style: const TextStyle(
                color: AuthPalette.subtle,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandPillarRow extends StatelessWidget {
  const _BrandPillarRow({
    required this.icon,
    required this.label,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AuthPalette.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AuthPalette.accent.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(icon, size: 17, color: AuthPalette.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AuthPalette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(color: AuthPalette.subtle, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthHeading extends StatelessWidget {
  const _AuthHeading({
    required this.title,
    required this.subtitle,
    required this.compact,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AuthPalette.ink,
            fontSize: compact ? 28 : 34,
            fontWeight: FontWeight.w800,
            height: 1.1,
            letterSpacing: -1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AuthPalette.muted,
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child, this.compact = false});

  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return PlannerEntrance(
      delay: 50,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 14 : 26),
        decoration: BoxDecoration(
          color: AuthPalette.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AuthPalette.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x55000000),
              blurRadius: 36,
              offset: Offset(0, 18),
            ),
          ],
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
    this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  bool _focused = false;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noMotion = MediaQuery.disableAnimationsOf(context);
    final isPassword = widget.obscureText;

    return AnimatedContainer(
      duration: noMotion ? Duration.zero : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: _focused ? AuthPalette.surfaceElevated : AuthPalette.canvasDeep,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _focused ? AuthPalette.accent : AuthPalette.border,
          width: _focused ? 1.4 : 1,
        ),
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: isPassword && !_revealed,
        enableSuggestions: !isPassword,
        autocorrect: !isPassword,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        autofillHints: widget.autofillHints,
        validator: widget.validator,
        style: const TextStyle(color: AuthPalette.ink, fontSize: 14.5),
        cursorColor: AuthPalette.accent,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: Icon(
            widget.icon,
            color: _focused ? AuthPalette.accent : AuthPalette.subtle,
            size: 19,
          ),
          suffixIcon: isPassword
              ? IconButton(
                  tooltip: _revealed ? 'Hide password' : 'Show password',
                  onPressed: () => setState(() => _revealed = !_revealed),
                  icon: Icon(
                    _revealed
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: AuthPalette.muted,
                  ),
                )
              : null,
          labelStyle: const TextStyle(color: AuthPalette.muted, fontSize: 13.5),
          hintStyle: const TextStyle(color: AuthPalette.subtle, fontSize: 13.5),
          errorStyle: const TextStyle(color: AuthPalette.error, fontSize: 11.5),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isBusy;

    return PlannerPress(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: enabled
              ? const LinearGradient(
                  colors: [AuthPalette.accent, AuthPalette.accentCyan],
                )
              : null,
          color: enabled ? null : AuthPalette.surfaceElevated,
          border: enabled ? null : Border.all(color: AuthPalette.border),
        ),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: AuthPalette.accentInk,
              disabledForegroundColor: AuthPalette.subtle,
              minimumSize: const Size(48, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              textStyle: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.15,
              ),
            ),
            child: isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AuthPalette.accent,
                    ),
                  )
                : Row(
                    children: [
                      Expanded(child: Text(label)),
                      const Icon(Icons.arrow_forward_rounded, size: 19),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class AuthProviderButton extends StatelessWidget {
  const AuthProviderButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isBusy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return PlannerPress(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: isBusy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 19),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: AuthPalette.ink,
          disabledForegroundColor: AuthPalette.subtle,
          backgroundColor: AuthPalette.canvasDeep,
          side: const BorderSide(color: AuthPalette.border),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'OR CONTINUE WITH'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AuthPalette.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  color: AuthPalette.subtle,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const Expanded(child: Divider(color: AuthPalette.border)),
      ],
    );
  }
}
