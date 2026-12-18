// Onboarding Screen
// 4 swipeable slides showcasing Home, Timeline, Calendar, and Stats features

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/route_names.dart';
import '../../../core/services/onboarding_service.dart';
import '../../widgets/onboarding/onboarding_page_view.dart';
import '../../widgets/onboarding/onboarding_previews.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      title: 'Your Day at a Glance',
      subtitle: 'Wake up to a personalized dashboard showing today\'s tasks, routine progress, and what\'s coming up next.',
      icon: Icons.dashboard_outlined,
      accentColor: const Color(0xFFFFB300), // warmAmber
      previewBuilder: buildHomePreview,
    ),
    OnboardingSlide(
      title: 'Visual Daily Timeline',
      subtitle: 'See your entire day on a vertical timeline with a live current-time indicator and color-coded task statuses.',
      icon: Icons.timeline_outlined,
      accentColor: const Color(0xFF00E5FF), // primaryCyan
      previewBuilder: buildTimelinePreview,
    ),
    OnboardingSlide(
      title: 'Smart Calendar Planning',
      subtitle: 'Switch between Day, Week, and Month views. Recurring routines, smart alarms, and reminders — all in one place.',
      icon: Icons.calendar_month_outlined,
      accentColor: const Color(0xFFBB86FC), // softPurple
      previewBuilder: buildCalendarPreview,
    ),
    OnboardingSlide(
      title: 'Track Your Progress',
      subtitle: 'Weekly completion rates, streak tracking, routine consistency heatmaps, and productivity charts.',
      icon: Icons.bar_chart_outlined,
      accentColor: const Color(0xFF69F0AE), // softGreen
      previewBuilder: buildStatsPreview,
      isLast: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSkip() {
    _completeOnboarding();
  }

  void _onNext() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onGetStarted() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    await OnboardingService.setOnboardingCompleted();
    if (mounted) {
      context.go(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact =
                constraints.maxHeight < 650 ||
                constraints.maxWidth > constraints.maxHeight;
            final indicatorSpacing = isCompact ? 8.0 : 16.0;
            final bottomSpacing = isCompact ? 8.0 : 16.0;

            return Column(
              children: [
                SizedBox(height: isCompact ? 4 : 8),

                // Scrollable slide content
                Expanded(
                  child: OnboardingPageView(
                    slides: _slides,
                    onPageChanged: (page) =>
                        setState(() => _currentPage = page),
                    currentPage: _currentPage,
                    pageController: _pageController,
                  ),
                ),

                // Bottom controls remain outside the scroll view
                Padding(
                  padding: EdgeInsets.symmetric(vertical: indicatorSpacing),
                  child: OnboardingPageIndicator(
                    currentPage: _currentPage,
                    totalPages: _slides.length,
                  ),
                ),
                OnboardingActions(
                  currentPage: _currentPage,
                  totalPages: _slides.length,
                  onSkip: _onSkip,
                  onNext: _onNext,
                  onGetStarted: _onGetStarted,
                ),
                SizedBox(height: bottomSpacing),
              ],
            );
          },
        ),
      ),
    );
  }
}
