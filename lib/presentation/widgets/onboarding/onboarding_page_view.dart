// Onboarding Page View Widget - Part 1: Data Model & Page View

import 'package:flutter/material.dart';

/// Data model for a single onboarding slide
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.previewBuilder,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget Function(BuildContext) previewBuilder;
  final bool isLast;
}

/// Custom page view for onboarding with parallax effect
class OnboardingPageView extends StatefulWidget {
  const OnboardingPageView({
    super.key,
    required this.slides,
    required this.onPageChanged,
    required this.currentPage,
    required this.pageController,
  });

  final List<OnboardingSlide> slides;
  final ValueChanged<int> onPageChanged;
  final int currentPage;
  final PageController pageController;

  @override
  State<OnboardingPageView> createState() => _OnboardingPageViewState();
}

class _OnboardingPageViewState extends State<OnboardingPageView>
    with TickerProviderStateMixin {
  late final AnimationController _parallaxController;

  @override
  void initState() {
    super.initState();
    _parallaxController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _parallaxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: widget.pageController,
      onPageChanged: widget.onPageChanged,
      physics: const ClampingScrollPhysics(),
      itemCount: widget.slides.length,
      itemBuilder: (context, index) {
        final slide = widget.slides[index];
        final isActive = index == widget.currentPage;

        return _OnboardingSlideWidget(slide: slide, isActive: isActive);
      },
    );
  }
}

/// Individual slide widget with animated entrance
class _OnboardingSlideWidget extends StatefulWidget {
  const _OnboardingSlideWidget({required this.slide, required this.isActive});

  final OnboardingSlide slide;
  final bool isActive;

  @override
  State<_OnboardingSlideWidget> createState() => _OnboardingSlideWidgetState();
}

class _OnboardingSlideWidgetState extends State<_OnboardingSlideWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    if (widget.isActive) {
      _controller.forward();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..duration = Duration.zero
        ..value = widget.isActive ? 1 : 0;
    } else {
      _controller.duration = const Duration(milliseconds: 600);
      if (widget.isActive && _controller.status == AnimationStatus.dismissed) {
        _controller.forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant _OnboardingSlideWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.isActive ? 1 : 0;
    } else if (widget.isActive && !oldWidget.isActive) {
      _controller.forward(from: 0);
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(position: _slideAnimation, child: child),
        );
      },
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxHeight < 600 ||
                constraints.maxWidth > constraints.maxHeight;
            final iconSize = constraints.maxHeight < 600
                ? 64.0
                : constraints.maxHeight < 760
                ? 78.0
                : 100.0;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 20 : 24,
                    vertical: compact ? 8 : 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildIcon(theme, iconSize),
                      SizedBox(height: compact ? 16 : 32),
                      _buildTitle(theme),
                      SizedBox(height: compact ? 10 : 16),
                      _buildSubtitle(theme),
                      SizedBox(height: compact ? 18 : 32),
                      widget.slide.previewBuilder(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIcon(ThemeData theme, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            widget.slide.accentColor.withValues(alpha: 0.25),
            widget.slide.accentColor.withValues(alpha: 0.05),
            Colors.transparent,
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: widget.slide.accentColor.withValues(alpha: 0.3),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Icon(
          widget.slide.icon,
          size: size * .48,
          color: widget.slide.accentColor,
        ),
      ),
    );
  }

  Widget _buildTitle(ThemeData theme) {
    return Text(
      widget.slide.title,
      style: theme.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurface,
        height: 1.2,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle(ThemeData theme) {
    return Text(
      widget.slide.subtitle,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        height: 1.6,
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Page indicator dots
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.onTap,
    this.activeColor,
    this.inactiveColor,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int>? onTap;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = activeColor ?? theme.colorScheme.primary;
    final inactive =
        inactiveColor ??
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        final isActive = index == currentPage;
        return GestureDetector(
          onTap: onTap != null ? () => onTap!(index) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: isActive ? 28 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: isActive ? color : inactive,
              borderRadius: BorderRadius.circular(5),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// Onboarding action buttons (Skip, Next, Get Started)
class OnboardingActions extends StatelessWidget {
  const OnboardingActions({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onSkip,
    required this.onNext,
    required this.onGetStarted,
    this.skipText = 'Skip',
    this.nextText = 'Next',
    this.getStartedText = 'Get Started',
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onGetStarted;
  final String skipText;
  final String nextText;
  final String getStartedText;

  bool get isLastPage => currentPage == totalPages - 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Skip button (hidden on last page)
          if (!isLastPage)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                skipText,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            const SizedBox(width: 80),

          // Next / Get Started button
          FilledButton(
            onPressed: isLastPage ? onGetStarted : onNext,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              isLastPage ? getStartedText : nextText,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
