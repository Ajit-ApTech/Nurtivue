import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../home/screens/main_navigation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Welcome to Nurtivue',
      subtitle: 'Your Complete Health Companion',
      description: 'Track your cycle, pregnancy journey, and postpartum recovery - all in one beautiful, privacy-first app.',
      icon: Icons.favorite_rounded,
      gradient: AppColors.goldGradient,
      accentColor: AppColors.gold,
    ),
    OnboardingPage(
      title: 'Period Tracking',
      subtitle: 'Personalized & Accurate',
      description: 'Log your periods, symptoms, and moods. Get personalized predictions based on YOUR cycle history, not generic assumptions.',
      icon: Icons.calendar_month_rounded,
      gradient: AppColors.fireGradient,
      accentColor: AppColors.fireRed,
    ),
    OnboardingPage(
      title: 'Pregnancy Journey',
      subtitle: 'Week-by-Week Guidance',
      description: 'Track your baby\'s development, log kick counts, schedule appointments, and prepare for the big day.',
      icon: Icons.child_care_rounded,
      gradient: AppColors.blueGradient,
      accentColor: AppColors.royalBlue,
    ),
    OnboardingPage(
      title: 'Postpartum Support',
      subtitle: 'Recovery & Baby Care',
      description: 'Monitor your recovery, track feedings, diapers, and baby sleep. Mental health check-ins when you need them.',
      icon: Icons.healing_rounded,
      gradient: [AppColors.coral, AppColors.roseGold, AppColors.tangerine],
      accentColor: AppColors.coral,
    ),
    OnboardingPage(
      title: 'Privacy First',
      subtitle: 'Your Data, Your Control',
      description: 'All data encrypted locally. Export or delete anytime. We never sell your personal health information.',
      icon: Icons.lock_rounded,
      gradient: AppColors.blueGradient,
      accentColor: AppColors.electricBlue,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    appState.completeOnboarding();
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigationScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPageData = _pages[_currentPage];
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.richBlack,
              AppColors.charcoal,
              currentPageData.accentColor.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip Button with gold accent
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Skip',
                      style: AppTheme.labelLarge.copyWith(
                        color: AppColors.gold.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildPage(_pages[index]);
                  },
                ),
              ),
              
              // Page Indicators
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _pages.length,
                    (index) => _buildDot(index, currentPageData.accentColor),
                  ),
                ),
              ),
              
              // Buttons
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Next / Get Started Button
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: currentPageData.gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: currentPageData.accentColor.withValues(alpha: 0.5),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            _currentPage == _pages.length - 1
                                ? 'Get Started ✨'
                                : 'Next →',
                            style: AppTheme.titleMedium.copyWith(
                              color: _isLightAccent(currentPageData.accentColor)
                                  ? AppColors.richBlack
                                  : AppColors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon Container with premium look
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: page.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(45),
              boxShadow: [
                BoxShadow(
                  color: page.accentColor.withValues(alpha: 0.5),
                  blurRadius: 50,
                  offset: const Offset(0, 20),
                ),
                BoxShadow(
                  color: page.accentColor.withValues(alpha: 0.2),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Icon(
              page.icon,
              size: 75,
              color: _isLightAccent(page.accentColor)
                  ? AppColors.richBlack
                  : AppColors.white,
            ),
          ),
          const SizedBox(height: 48),
          
          // Title with gold accent
          Text(
            page.title,
            style: AppTheme.displaySmall.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          
          // Subtitle Badge with gradient border
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  page.accentColor.withValues(alpha: 0.2),
                  page.accentColor.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: page.accentColor.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Text(
              page.subtitle,
              style: AppTheme.titleMedium.copyWith(
                color: page.accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 28),
          
          // Description
          Text(
            page.description,
            style: AppTheme.bodyLarge.copyWith(
              color: AppColors.gray400,
              height: 1.7,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index, Color accentColor) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: _currentPage == index ? 30 : 10,
      height: 10,
      decoration: BoxDecoration(
        gradient: _currentPage == index 
            ? LinearGradient(colors: [accentColor, accentColor.withValues(alpha: 0.7)])
            : null,
        color: _currentPage == index ? null : AppColors.gray700,
        borderRadius: BorderRadius.circular(5),
        boxShadow: _currentPage == index 
            ? [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.5),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
    );
  }

  bool _isLightAccent(Color color) {
    // Check if the color is light enough to need dark text
    return color == AppColors.gold || 
           color == AppColors.champagneGold || 
           color == AppColors.lightGold ||
           color == AppColors.tangerine ||
           color == AppColors.coral;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnboardingPage {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final Color accentColor;

  OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.accentColor,
  });
}
