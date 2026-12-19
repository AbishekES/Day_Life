import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../../core/auth/auth_session_controller.dart';
import '../../widgets/planner/planner_ui.dart';
import 'auth_entry_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authSession});

  final AuthSessionController authSession;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isBusy = false;
  bool _phoneMode = false;
  bool _codeSent = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _runAuthAction(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _infoMessage = null;
    });
    try {
      await action();
      if (!mounted) return;
      if (widget.authSession.hasAccess) {
        context.go(RouteNames.home);
      } else if (successMessage != null) {
        setState(() => _infoMessage = successMessage);
      }
    } catch (error) {
      if (mounted) setState(() => _errorMessage = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _signInWithEmail() async {
    if (!_formKey.currentState!.validate()) return;
    await _runAuthAction(
      () => widget.authSession.signInWithEmail(
        _emailController.text,
        _passwordController.text,
      ),
    );
  }

  Future<void> _sendPasswordReset() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorMessage = 'Enter your email address first.');
      return;
    }
    await _runAuthAction(
      () => widget.authSession.sendPasswordReset(email),
      successMessage: 'Password reset email sent.',
    );
  }

  Future<void> _sendPhoneCode() async {
    final phone = _phoneController.text.trim();
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      setState(
        () => _errorMessage =
            'Use an international number, for example +15551234567.',
      );
      return;
    }
    await _runAuthAction(() async {
      await widget.authSession.sendPhoneCode(phone);
      if (mounted && !widget.authSession.hasAccess) {
        setState(() => _codeSent = true);
      }
    });
  }

  Future<void> _verifyPhoneCode() async {
    if (_codeController.text.trim().length < 4) {
      setState(() => _errorMessage = 'Enter the SMS verification code.');
      return;
    }
    await _runAuthAction(
      () => widget.authSession.verifyPhoneCode(_codeController.text),
    );
  }

  Future<void> _continueAsGuest() =>
      _runAuthAction(widget.authSession.enterGuestMode);

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@')) return 'Enter a valid email.';
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Enter your password.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 650;
    final authEnabled = widget.authSession.isFirebaseConfigured;

    return AuthEntryLayout(
      title: 'Welcome back.',
      subtitle: 'Pick up where you left off with a calm, structured day.',
      sideTagline: 'Your tasks, routines, and alarms stay local-first.',
      authSession: widget.authSession,
      errorMessage: _errorMessage,
      onContinueAsGuest: _continueAsGuest,
      form: AuthFormCard(
        compact: compact,
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final chip = _MethodChip(
                      label: _phoneMode ? 'Phone OTP' : 'Email',
                      icon: _phoneMode
                          ? Icons.sms_outlined
                          : Icons.alternate_email_rounded,
                    );
                    if (constraints.maxWidth < 260) {
                      return Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 8,
                        children: [const PlannerEyebrow('SIGN IN'), chip],
                      );
                    }
                    return Row(
                      children: [
                        const Expanded(child: PlannerEyebrow('SIGN IN')),
                        chip,
                      ],
                    );
                  },
                ),
                SizedBox(height: compact ? 14 : 20),
                if (!_phoneMode) ...[
                  AuthTextField(
                    label: 'Email address',
                    hint: 'you@example.com',
                    icon: Icons.email_outlined,
                    controller: _emailController,
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                  ),
                  SizedBox(height: compact ? 10 : 13),
                  AuthTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    icon: Icons.lock_outline_rounded,
                    controller: _passwordController,
                    validator: _validatePassword,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isBusy || !authEnabled
                          ? null
                          : _sendPasswordReset,
                      style: TextButton.styleFrom(
                        foregroundColor: AuthPalette.accent,
                        disabledForegroundColor: AuthPalette.subtle,
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  const SizedBox(height: 2),
                  AuthPrimaryButton(
                    label: 'Sign in',
                    isBusy: _isBusy,
                    onPressed: !authEnabled || _isBusy
                        ? null
                        : _signInWithEmail,
                  ),
                ] else ...[
                  AuthTextField(
                    label: 'Phone number',
                    hint: '+15551234567',
                    icon: Icons.phone_outlined,
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                  ),
                  if (_codeSent) ...[
                    const SizedBox(height: 12),
                    AuthTextField(
                      label: 'SMS verification code',
                      hint: 'Enter the code',
                      icon: Icons.sms_outlined,
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.oneTimeCode],
                    ),
                  ],
                  const SizedBox(height: 14),
                  AuthPrimaryButton(
                    label: _codeSent ? 'Verify and continue' : 'Send code',
                    isBusy: _isBusy,
                    onPressed: !authEnabled || _isBusy
                        ? null
                        : _codeSent
                        ? _verifyPhoneCode
                        : _sendPhoneCode,
                  ),
                ],
                const SizedBox(height: 18),
                const AuthDivider(),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 320) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthProviderButton(
                            label: 'Google',
                            icon: Icons.g_mobiledata_rounded,
                            isBusy: _isBusy,
                            onPressed: !authEnabled || _isBusy || _phoneMode
                                ? null
                                : () => _runAuthAction(
                                    widget.authSession.signInWithGoogle,
                                  ),
                          ),
                          const SizedBox(height: 10),
                          AuthProviderButton(
                            label: 'Apple',
                            icon: Icons.apple,
                            isBusy: _isBusy,
                            onPressed:
                                !authEnabled ||
                                    _isBusy ||
                                    _phoneMode ||
                                    !widget.authSession.appleSignInAvailable
                                ? null
                                : () => _runAuthAction(
                                    widget.authSession.signInWithApple,
                                  ),
                          ),
                        ],
                      );
                    }
                    final buttonWidth = (constraints.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: buttonWidth,
                          child: AuthProviderButton(
                            label: 'Google',
                            icon: Icons.g_mobiledata_rounded,
                            isBusy: _isBusy,
                            onPressed: !authEnabled || _isBusy || _phoneMode
                                ? null
                                : () => _runAuthAction(
                                    widget.authSession.signInWithGoogle,
                                  ),
                          ),
                        ),
                        SizedBox(
                          width: buttonWidth,
                          child: AuthProviderButton(
                            label: 'Apple',
                            icon: Icons.apple,
                            isBusy: _isBusy,
                            onPressed:
                                !authEnabled ||
                                    _isBusy ||
                                    _phoneMode ||
                                    !widget.authSession.appleSignInAvailable
                                ? null
                                : () => _runAuthAction(
                                    widget.authSession.signInWithApple,
                                  ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: !authEnabled || _isBusy
                      ? null
                      : () => setState(() {
                          _phoneMode = !_phoneMode;
                          _codeSent = false;
                          _errorMessage = null;
                        }),
                  style: TextButton.styleFrom(
                    foregroundColor: AuthPalette.muted,
                    disabledForegroundColor: AuthPalette.subtle,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: Icon(
                    _phoneMode ? Icons.email_outlined : Icons.phone_outlined,
                    size: 17,
                  ),
                  label: Text(
                    _phoneMode ? 'Use email instead' : 'Continue with phone',
                  ),
                ),
                if (_infoMessage != null) ...[
                  const SizedBox(height: 6),
                  AuthMessage(message: _infoMessage!),
                ],
                const SizedBox(height: 4),
                Container(height: 1, color: AuthPalette.border),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'New to DayLife?',
                      style: TextStyle(
                        color: AuthPalette.muted,
                        fontSize: 13.5,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(RouteNames.register),
                      style: TextButton.styleFrom(
                        foregroundColor: AuthPalette.accent,
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Create an account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AuthPalette.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AuthPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AuthPalette.accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AuthPalette.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
