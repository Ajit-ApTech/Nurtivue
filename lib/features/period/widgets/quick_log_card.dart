import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class QuickLogCard extends StatelessWidget {
  final bool isOnPeriod;
  final VoidCallback onStartPeriod;
  final VoidCallback onEndPeriod;

  const QuickLogCard({
    super.key,
    required this.isOnPeriod,
    required this.onStartPeriod,
    required this.onEndPeriod,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isOnPeriod ? onEndPeriod : onStartPeriod,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isOnPeriod 
                ? [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)]
                : [AppColors.fireRed.withValues(alpha: 0.2), AppColors.fireRed.withValues(alpha: 0.1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isOnPeriod ? AppColors.gold.withValues(alpha: 0.5) : AppColors.fireRed.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isOnPeriod ? AppColors.gold : AppColors.fireRed).withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isOnPeriod ? AppColors.goldGradient : AppColors.fireGradient,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (isOnPeriod ? AppColors.gold : AppColors.fireRed).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                isOnPeriod ? Icons.check_circle_rounded : Icons.add_circle_rounded,
                color: isOnPeriod ? AppColors.richBlack : AppColors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isOnPeriod ? 'Period in Progress' : 'Start Your Period',
                    style: AppTheme.titleMedium.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOnPeriod ? 'Tap to end your period' : 'Tap to log period start',
                    style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isOnPeriod ? AppColors.gold : AppColors.fireRed,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
