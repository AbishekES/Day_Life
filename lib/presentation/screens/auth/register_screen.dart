import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../../core/auth/auth_session_controller.dart';
import '../../widgets/planner/planner_ui.dart';
import 'auth_entry_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.authSession});

  final AuthSessionController authSession;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isBusy = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    await _runAuthAction(() async {
      final result = await widget.authSession.registerWithEmail(
        _emailController.text,
        _passwordController.text,
        displayName: _nameController.text,
      );
      if (result.verificationSent) {
        _infoMessage =
            'Verification email sent. You can verify your address '
            'from your inbox.';
      } else if (result.verificationError != null) {
        _infoMessage =
            'Account created. Email verification could not be sent: '
            '${result.verificationError}';
      }
    });
  }

  Future<void> _continueAsGuest() =>
      _runAuthAction(widget.authSession.enterGuestMode);

  String? _validateName(String? value) =>
      (value?.trim().isNotEmpty ?? false) ? null : 'Enter your name.';

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@')) return 'Enter a valid email.';
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) return 'Use at least 6 characters.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 650;
    final authEnabled = widget.authSession.isFirebaseConfigured;

    return AuthEntryLayout(
      title: 'Create your account.',
      subtitle: 'A clean foundation for the routines and days ahead.',
      sideTagline: 'Private by default with local-first scheduling.',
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
                    final chip = Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AuthPalette.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AuthPalette.border),
                      ),
                      child: const Text(
                        'New account',
                        style: TextStyle(
                          color: AuthPalette.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                    if (constraints.maxWidth < 260) {
                      return Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 8,
                        children: [const PlannerEyebrow('GET STARTED'), chip],
                      );
                    }
                    return Row(
                      children: [
                        const Expanded(child: PlannerEyebrow('GET STARTED')),
                        chip,
                      ],
                    );
                  },
                ),
                SizedBox(height: compact ? 14 : 20),
                AuthTextField(
                  label: 'Full name',
                  hint: 'Your name',
                  icon: Icons.person_outline_rounded,
                  controller: _nameController,
                  validator: _validateName,
                  autofillHints: const [AutofillHints.name],
                ),
                SizedBox(height: compact ? 9 : 13),
                AuthTextField(
                  label: 'Email address',
                  hint: 'you@example.com',
                  icon: Icons.email_outlined,
                  controller: _emailController,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                SizedBox(height: compact ? 9 : 13),
                AuthTextField(
                  label: 'Password',
                  hint: 'At least 6 characters',
                  icon: Icons.lock_outline_rounded,
                  controller: _passwordController,
                  validator: _validatePassword,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 13,
                      color: AuthPalette.subtle,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Passwords are hidden by default and secured via Firebase Auth.',
                        style: TextStyle(
                          color: AuthPalette.subtle,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 14 : 18),
                AuthPrimaryButton(
                  label: 'Create account',
                  isBusy: _isBusy,
                  onPressed: !authEnabled || _isBusy ? null : _createAccount,
                ),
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
                            onPressed: !authEnabled || _isBusy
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
                            onPressed: !authEnabled || _isBusy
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
                if (_infoMessage != null) ...[
                  const SizedBox(height: 12),
                  AuthMessage(message: _infoMessage!),
                ],
                const SizedBox(height: 12),
                Container(height: 1, color: AuthPalette.border),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(
                        color: AuthPalette.muted,
                        fontSize: 13.5,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(RouteNames.login),
                      style: TextButton.styleFrom(
                        foregroundColor: AuthPalette.accent,
                        textStyle: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Sign in'),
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
