import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/shared/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingSlideData> _slides = [
    OnboardingSlideData(
      title: 'Enterprise Management Simplfied',
      description: 'Streamline your construction tasks, team operations, finances, and leads in a single unified SaaS experience.',
      icon: Icons.business_rounded,
      gradientColors: [const Color(0xff0ea5e9), const Color(0xff0284c7)],
    ),
    OnboardingSlideData(
      title: 'Intelligent Project Hub',
      description: 'Plan project tasks, track real-time visual progress boards, estimate costs, and keep site teams aligned.',
      icon: Icons.account_tree_rounded,
      gradientColors: [const Color(0xff8b5cf6), const Color(0xff7c3aed)],
    ),
    OnboardingSlideData(
      title: 'Automated CRM Pipeline',
      description: 'Nurture client opportunities, log meetings, set follow-up tasks, and track conversion funnel analytics.',
      icon: Icons.hub_rounded,
      gradientColors: [const Color(0xff10b981), const Color(0xff059669)],
    ),
    OnboardingSlideData(
      title: 'Ledger & Stock Logistics',
      description: 'Manage warehouse inventory, issue dispatches, track project expenditures, and simulate invoice payment approvals.',
      icon: Icons.receipt_long_rounded,
      gradientColors: [const Color(0xfff97316), const Color(0xffea580c)],
    ),
  ];

  void _finishOnboarding() {
    ref.read(authProvider.notifier).completeOnboarding();
    context.go('/login');
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient decoration
          Positioned(
            top: -150,
            right: -150,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _slides[_currentIndex].gradientColors.first.withOpacity(0.15),
                boxShadow: [
                  BoxShadow(
                    color: _slides[_currentIndex].gradientColors.first.withOpacity(0.15),
                    blurRadius: 100,
                    spreadRadius: 50,
                  )
                ],
              ),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final slide = _slides[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    // Large Animated icon in a bubble
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: slide.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: slide.gradientColors.first.withOpacity(0.3),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          )
                        ],
                      ),
                      child: Icon(
                        slide.icon,
                        color: Colors.white,
                        size: 72,
                      ),
                    ),
                    const SizedBox(height: 56),
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? const Color(0xff94a3b8) : const Color(0xff64748b),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Navigations and Skip Buttons
          Positioned(
            bottom: 60,
            left: 32,
            right: 32,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Slide Indicators
                Row(
                  children: List.generate(_slides.length, (index) {
                    final isSelected = _currentIndex == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 6),
                      height: 8,
                      width: isSelected ? 24 : 8,
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? _slides[_currentIndex].gradientColors.first
                            : (isDark ? Colors.white24 : Colors.black12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                // Buttons
                _currentIndex == _slides.length - 1
                    ? ElevatedButton(
                        onPressed: _finishOnboarding,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _slides[_currentIndex].gradientColors.first,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          shadowColor: _slides[_currentIndex].gradientColors.first.withOpacity(0.3),
                        ),
                        child: const Row(
                          children: [
                            Text('Get Started', style: TextStyle(fontWeight: FontWeight.w600)),
                            SizedBox(width: 6),
                            Icon(Icons.arrow_forward, size: 16),
                          ],
                        ),
                      )
                    : Row(
                        children: [
                          TextButton(
                            onPressed: _finishOnboarding,
                            child: Text(
                              'Skip',
                              style: TextStyle(
                                color: isDark ? const Color(0xff94a3b8) : const Color(0xff64748b),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                              );
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: _slides[_currentIndex].gradientColors.first,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingSlideData {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradientColors;

  OnboardingSlideData({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradientColors,
  });
}
