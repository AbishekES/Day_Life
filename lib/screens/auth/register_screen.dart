import 'package:daylife/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/social_auth_buttons.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    final error = await auth.signUp(
      email: _email.text.trim(),
      password: _password.text,
      fullName: _name.text.trim(),
    );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (auth.requiresEmailVerification) {
      // Email confirmation is enabled on the project: stay in a pending state
      // and collect the 6-digit code instead of redirecting to Login.
      context.go('/verify-email');
    } else if (auth.isAuthenticated) {
      // Auto-confirm project setting: a verified session is already active.
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = paletteOf(context);
    final auth = context.watch<AuthProvider>();
    return AuthScaffold(
      title: 'Create account',
      subtitle:
          'Keep your routines and alarms backed up across devices while staying offline-first.',
      showBack: true,
      backRoute: '/login',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.alternate_email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  obscureText: _obscure,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Minimum 6 characters'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirm,
                  decoration: const InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: _obscure,
                  validator: (v) => v != _password.text ? 'Passwords must match' : null,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: auth.isBusy ? null : _submit,
                  icon: auth.isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.person_add_alt_1),
                  label: const Text('Create Account'),
                ),
              ],
            ),
          ),
          const SocialAuthButtons(),
          Center(
            child: TextButton(
              onPressed: () => context.go('/login'),
              child: Text(
                'Already have an account? Sign in',
                style: TextStyle(color: c.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
