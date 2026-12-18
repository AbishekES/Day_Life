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
      subtitle: 'A little more structure for the days ahead.',
      authSession: widget.authSession,
      errorMessage: _errorMessage,
      onContinueAsGuest: _continueAsGuest,
      form: AuthFormCard(
        compact: compact,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PlannerEyebrow('GET STARTED'),
              SizedBox(height: compact ? 14 : 18),
              AuthTextField(
                label: 'Full name',
                hint: 'Your name',
                icon: Icons.person_outline_rounded,
                controller: _nameController,
                validator: _validateName,
              ),
              SizedBox(height: compact ? 9 : 12),
              AuthTextField(
                label: 'Email address',
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                controller: _emailController,
                validator: _validateEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: compact ? 9 : 12),
              AuthTextField(
                label: 'Password',
                hint: 'At least 6 characters',
                icon: Icons.lock_outline_rounded,
                controller: _passwordController,
                validator: _validatePassword,
                obscureText: true,
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: compact ? 12 : 16),
              AuthPrimaryButton(
                label: 'Create account',
                isBusy: _isBusy,
                onPressed: !authEnabled || _isBusy ? null : _createAccount,
              ),
              const SizedBox(height: 16),
              const _AuthDivider(),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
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
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: TextStyle(color: PlannerColors.muted, fontSize: 14),
                  ),
                  TextButton(
                    onPressed: () => context.go(RouteNames.login),
                    child: const Text('Sign in'),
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

class _AuthDivider extends StatelessWidget {
  const _AuthDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: PlannerColors.line)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR CONTINUE WITH',
            style: TextStyle(
              color: PlannerColors.muted,
              fontSize: 10,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(child: Divider(color: PlannerColors.line)),
      ],
    );
  }
}
