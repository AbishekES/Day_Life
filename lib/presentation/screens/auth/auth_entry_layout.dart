import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../widgets/planner/planner_ui.dart';

class AuthEntryLayout extends StatelessWidget {
  const AuthEntryLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
  });

  final String title;
  final String subtitle;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PlannerColors.background,
      appBar: AppBar(
        backgroundColor: PlannerColors.background,
        foregroundColor: PlannerColors.ink,
        surfaceTintColor: Colors.transparent,
        title: const PlannerBrandTitle(title: 'DayLife'),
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
            final compact =
                constraints.maxHeight < 650 ||
                constraints.maxWidth > constraints.maxHeight;
            const verticalPadding = 16.0;
            const bottomPadding = 24.0;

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
                              Expanded(child: form),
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
                              form,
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
    this.obscureText = false,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;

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
      child: TextField(
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: TextInputAction.next,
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
  const AuthPrimaryButton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return PlannerPress(
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: null,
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
          child: Row(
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
