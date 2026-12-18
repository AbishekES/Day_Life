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
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _controller.duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 600);

    if (disableAnimations) {
      _controller.value = widget.isActive ? 1 : 0;
    } else if (widget.isActive &&
        _controller.status != AnimationStatus.forward &&
        _controller.status != AnimationStatus.completed) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _OnboardingSlideWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller.value = widget.isActive ? 1 : 0;
      return;
    }

    if (widget.isActive && !oldWidget.isActive) {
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

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isShort = constraints.maxHeight < 650;
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          final isTablet = constraints.maxWidth >= 600;
          final compact = isShort || isLandscape;
          final horizontalPadding = isTablet ? 48.0 : 24.0;
          final topPadding = compact ? 8.0 : 16.0;
          final sectionSpacing = compact ? 10.0 : 16.0;
          final previewSpacing = compact ? 24.0 : 48.0;
          final circleSize = (constraints.maxHeight * (compact ? 0.13 : 0.18))
              .clamp(64.0, 100.0)
              .toDouble();

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(position: _slideAnimation, child: child),
              );
            },
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topPadding,
                horizontalPadding,
                16,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildIcon(theme, circleSize, compact),
                    SizedBox(height: compact ? 16 : 40),
                    _buildTitle(theme, compact),
                    SizedBox(height: sectionSpacing),
                    _buildSubtitle(theme, compact),
                    SizedBox(height: previewSpacing),
                    widget.slide.previewBuilder(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildIcon(ThemeData theme, double circleSize, bool compact) {
    return Container(
      width: circleSize,
      height: circleSize,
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
          size: compact ? 32 : 48,
          color: widget.slide.accentColor,
        ),
      ),
    );
  }

  Widget _buildTitle(ThemeData theme, bool compact) {
    return Text(
      widget.slide.title,
      style: theme.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurface,
        height: 1.2,
        fontSize: compact ? 28 : null,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle(ThemeData theme, bool compact) {
    return Text(
      widget.slide.subtitle,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        height: compact ? 1.4 : 1.6,
        fontSize: compact ? 14 : null,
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            MediaQuery.sizeOf(context).height < 650 ||
            constraints.maxWidth > constraints.maxHeight;
        final verticalPadding = isCompact ? 8.0 : 16.0;
        final buttonPadding = isCompact
            ? const EdgeInsets.symmetric(horizontal: 24, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 32, vertical: 14);

        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            verticalPadding,
            24,
            verticalPadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Skip button (hidden on last page)
              if (!isLastPage)
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    padding: buttonPadding,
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
                  padding: buttonPadding,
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
      },
    );
  }
}
