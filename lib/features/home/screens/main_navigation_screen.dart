import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../period/screens/period_home_screen.dart';
import '../../pregnancy/screens/pregnancy_home_screen.dart';
import '../../postpartum/screens/postpartum_home_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../../settings/screens/settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const PeriodHomeScreen(),
    const CalendarScreen(),
    const InsightsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        // Determine active color based on mode
        final activeColor = _getActiveColor(appState.currentMode);
        final homeIcon = _getHomeIcon(appState.currentMode);
        final homeLabel = _getHomeLabel(appState.currentMode);
        
        // Update screens based on mode
        _screens[0] = _getHomeScreen(appState.currentMode);
        
        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
              border: Border(
                top: BorderSide(
                  color: activeColor.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: homeIcon,
                      label: homeLabel,
                      index: 0,
                      activeColor: activeColor,
                    ),
                    _buildNavItem(
                      icon: Icons.calendar_month_rounded,
                      label: 'Calendar',
                      index: 1,
                      activeColor: activeColor,
                    ),
                    _buildNavItem(
                      icon: Icons.insights_rounded,
                      label: 'Insights',
                      index: 2,
                      activeColor: activeColor,
                    ),
                    _buildNavItem(
                      icon: Icons.settings_rounded,
                      label: 'Settings',
                      index: 3,
                      activeColor: activeColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required Color activeColor,
  }) {
    final isActive = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 20 : 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: isActive 
              ? LinearGradient(
                  colors: [
                    activeColor.withValues(alpha: 0.2),
                    activeColor.withValues(alpha: 0.1),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          border: isActive 
              ? Border.all(color: activeColor.withValues(alpha: 0.3))
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? activeColor : AppColors.gray500,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.labelSmall.copyWith(
                color: isActive ? activeColor : AppColors.gray500,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getActiveColor(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy:
        return AppColors.royalBlue;
      case UserMode.postpartum:
        return AppColors.gold;
      default:
        return AppColors.fireRed;
    }
  }

  IconData _getHomeIcon(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy:
        return Icons.child_care_rounded;
      case UserMode.postpartum:
        return Icons.healing_rounded;
      default:
        return Icons.water_drop_rounded;
    }
  }

  String _getHomeLabel(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy:
        return 'Pregnancy';
      case UserMode.postpartum:
        return 'Postpartum';
      default:
        return 'Period';
    }
  }

  Widget _getHomeScreen(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy:
        return const PregnancyHomeScreen();
      case UserMode.postpartum:
        return const PostpartumHomeScreen();
      default:
        return const PeriodHomeScreen();
    }
  }
}
