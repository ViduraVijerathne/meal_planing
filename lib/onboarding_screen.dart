import 'package:flutter/material.dart';
import 'package:meal_planing/signin_screen.dart';

import 'app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = <OnboardingPageData>[
    OnboardingPageData(
      icon: Icons.eco_outlined,
      title: 'Personalized Meal Planning',
      description:
          'AI-powered meal recommendations based on your health and food preferences.',
      startColor: Color(0xFF10B187),
      endColor: Color(0xFF0AA67F),
    ),
    OnboardingPageData(
      icon: Icons.calendar_month_outlined,
      title: 'Eat Seasonal, Stay Healthy',
      description:
          'We recommend locally available Sri Lankan seasonal foods automatically.',
      startColor: Color(0xFFFF9A00),
      endColor: Color(0xFFFF6A00),
    ),
    OnboardingPageData(
      icon: Icons.trending_up_rounded,
      title: 'Track Your Health Journey',
      description: 'Monitor BMI, calories, and nutrient progress weekly.',
      startColor: Color(0xFF3E79F6),
      endColor: Color(0xFF4B3CE8),
    ),
  ];

  late final PageController _pageController;
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _pages.length - 1;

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

  void _handleSkip() {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }

    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePrimaryAction() {
    if (_isLastPage) {
      _finishOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (context) => const SigninScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompactHeight = size.height < 760;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, isCompactHeight ? 18 : 24),
          child: Column(
            children: [
              _OnboardingHeader(onSkip: _handleSkip),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingPage(page: _pages[index]);
                  },
                ),
              ),
              _PageIndicator(count: _pages.length, activeIndex: _currentPage),
              SizedBox(height: isCompactHeight ? 18 : 30),
              _PrimaryButton(
                label: _isLastPage ? 'Get Started' : 'Next',
                onPressed: _handlePrimaryAction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Fit',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: 'Viora',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.brandGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.secondaryText,
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Skip'),
        ),
      ],
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.page});

  final OnboardingPageData page;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxHeight < 620;

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: isCompact ? 12 : 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _IconCard(page: page, compact: isCompact),
                  SizedBox(height: isCompact ? 28 : 48),
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: isCompact ? 28 : 32,
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: isCompact ? 16 : 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      page.description,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: isCompact ? 18 : 20,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IconCard extends StatelessWidget {
  const _IconCard({required this.page, this.compact = false});

  final OnboardingPageData page;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 120.0 : 144.0;
    final radius = compact ? 26.0 : 30.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [page.startColor, page.endColor],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Icon(page.icon, color: Colors.white, size: compact ? 56 : 66),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: isActive ? 54 : 16,
          height: 16,
          decoration: BoxDecoration(
            color: isActive ? AppColors.brandGreen : AppColors.dotInactive,
            borderRadius: BorderRadius.circular(40),
          ),
        );
      }),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).height < 760;

    return SizedBox(
      width: double.infinity,
      height: isCompact ? 68 : 76,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.buttonColor,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: TextStyle(
            fontSize: isCompact ? 18 : 20,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: isCompact ? 26 : 30),
          ],
        ),
      ),
    );
  }
}

class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FitViora')),
      body: const Center(
        child: Text(
          'Onboarding complete',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class OnboardingPageData {
  const OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.startColor,
    required this.endColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color startColor;
  final Color endColor;
}
