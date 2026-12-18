import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/auth/auth_session_controller.dart';
import '../../widgets/planner/planner_ui.dart';

class AuthEntryLayout extends StatelessWidget {
  const AuthEntryLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.authSession,
    this.errorMessage,
    this.onContinueAsGuest,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final AuthSessionController authSession;
  final String? errorMessage;
  final VoidCallback? onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlannerColors.background,
      appBar: AppBar(
        backgroundColor: PlannerColors.background,
        foregroundColor: PlannerColors.ink,
        surfaceTintColor: Colors.transparent,
        title: const PlannerBrandTitle(title: 'DayLife'),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 790;
            final compact =
                constraints.maxHeight < 650 ||
                constraints.maxWidth > constraints.maxHeight;
            const verticalPadding = 16.0;
            const bottomPadding = 24.0;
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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0.0,
                    constraints.maxHeight - verticalPadding - bottomPadding,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1080 : 500),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: _AuthBrandPanel(
                                  title: title,
                                  subtitle: subtitle,
                                  compact: compact,
                                ),
                              ),
                              const SizedBox(width: 32),
                              Expanded(child: entry),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PlannerEntrance(
                                child: _AuthHeading(
                                  title: title,
                                  subtitle: subtitle,
                                  compact: compact,
                                ),
                              ),
                              SizedBox(height: compact ? 18 : 28),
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
    );
  }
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
          PlannerPress(
            child: OutlinedButton.icon(
              onPressed: onContinueAsGuest,
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('Continue as Guest'),
              style: OutlinedButton.styleFrom(
                foregroundColor: PlannerColors.blue,
                side: const BorderSide(color: PlannerColors.line),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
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
              color: PlannerColors.muted,
              fontSize: 11,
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
    final color = isError ? PlannerColors.pink : PlannerColors.cyan;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Text(
        message,
        style: TextStyle(color: color, fontSize: 13, height: 1.4),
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
    required this.compact,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return PlannerEntrance(
      child: PlannerCard(
        padding: compact ? 24 : 34,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff101b26), Color(0xff1c3c58)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PlannerEyebrow('PLAN · DO · REFLECT'),
            const SizedBox(height: 32),
            Icon(
              Icons.brightness_7_rounded,
              color: PlannerColors.blue,
              size: compact ? 38 : 48,
            ),
            const SizedBox(height: 20),
            Text(title, style: plannerDisplayStyle(compact ? 34 : 42)),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: const TextStyle(
                color: PlannerColors.muted,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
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
        Container(
          width: compact ? 52 : 64,
          height: compact ? 52 : 64,
          decoration: BoxDecoration(
            color: PlannerColors.blue.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: PlannerColors.blue.withValues(alpha: .24),
            ),
          ),
          child: const Icon(
            Icons.brightness_7_rounded,
            color: PlannerColors.blue,
            size: 28,
          ),
        ),
        SizedBox(height: compact ? 12 : 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: plannerDisplayStyle(compact ? 30 : 36),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: PlannerColors.muted,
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
      delay: 70,
      child: PlannerCard(padding: compact ? 16 : 22, child: child),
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
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  bool _focused = false;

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

    return AnimatedContainer(
      duration: noMotion ? Duration.zero : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: PlannerColors.panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _focused ? PlannerColors.blue : PlannerColors.line,
          width: _focused ? 1.5 : 1,
        ),
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        validator: widget.validator,
        style: const TextStyle(color: PlannerColors.ink),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          prefixIcon: Icon(widget.icon, color: PlannerColors.muted, size: 20),
          labelStyle: const TextStyle(color: PlannerColors.muted),
          hintStyle: const TextStyle(color: PlannerColors.muted),
          filled: true,
          fillColor: Colors.transparent,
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
    return PlannerPress(
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: PlannerColors.blue,
            foregroundColor: PlannerColors.shadowInk,
            disabledBackgroundColor: PlannerColors.blue,
            disabledForegroundColor: PlannerColors.shadowInk,
            minimumSize: const Size(48, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: isBusy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: PlannerColors.shadowInk,
                  ),
                )
              : Row(
                  children: [
                    Expanded(child: Text(label)),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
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
                width: 17,
                height: 17,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 19),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: PlannerColors.ink,
          side: const BorderSide(color: PlannerColors.line),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }
}
