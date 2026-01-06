import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/period_models.dart';

class CycleRingWidget extends StatelessWidget {
  final int currentCycleDay;
  final int averageCycleLength;
  final bool isOnPeriod;
  final PeriodPrediction? prediction;

  const CycleRingWidget({
    super.key,
    required this.currentCycleDay,
    required this.averageCycleLength,
    required this.isOnPeriod,
    this.prediction,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentCycleDay / averageCycleLength).clamp(0.0, 1.0);
    
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fireRed.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.fireRed.withValues(alpha: 0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ring
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              painter: _CycleRingPainter(
                progress: progress,
                isOnPeriod: isOnPeriod,
              ),
            ),
          ),
          // Center Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: AppColors.fireGradient,
                ).createShader(bounds),
                child: Text(
                  'Day $currentCycleDay',
                  style: AppTheme.displayMedium.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOnPeriod 
                        ? [AppColors.fireRed.withValues(alpha: 0.3), AppColors.fireRed.withValues(alpha: 0.1)]
                        : [AppColors.gold.withValues(alpha: 0.3), AppColors.gold.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOnPeriod ? AppColors.fireRed.withValues(alpha: 0.5) : AppColors.gold.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOnPeriod ? Icons.water_drop_rounded : Icons.spa_rounded,
                      color: isOnPeriod ? AppColors.fireRed : AppColors.gold,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getCyclePhase(),
                      style: AppTheme.labelMedium.copyWith(
                        color: isOnPeriod ? AppColors.fireRed : AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (prediction != null && !isOnPeriod) ...[
                const SizedBox(height: 12),
                Text(
                  _getDaysUntilPeriod(),
                  style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _getCyclePhase() {
    if (isOnPeriod) return 'On Period';
    if (currentCycleDay <= 5) return 'Menstrual Phase';
    if (currentCycleDay <= 13) return 'Follicular Phase';
    if (currentCycleDay <= 16) return 'Ovulation';
    return 'Luteal Phase';
  }

  String _getDaysUntilPeriod() {
    if (prediction == null) return '';
    final daysUntil = prediction!.expectedStartDate.difference(DateTime.now()).inDays;
    if (daysUntil <= 0) return 'Period expected today';
    if (daysUntil == 1) return '1 day until next period';
    return '$daysUntil days until next period';
  }
}

class _CycleRingPainter extends CustomPainter {
  final double progress;
  final bool isOnPeriod;

  _CycleRingPainter({required this.progress, required this.isOnPeriod});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 15;
    const strokeWidth = 12.0;

    // Background ring
    final bgPaint = Paint()
      ..color = AppColors.charcoal
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc with gradient
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: isOnPeriod 
            ? [AppColors.burntOrange, AppColors.fireRed, AppColors.crimson]
            : [AppColors.flameOrange, AppColors.gold, AppColors.metallicGold],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );

    // Glow effect at the end
    if (progress > 0) {
      final endAngle = -math.pi / 2 + 2 * math.pi * progress;
      final endPoint = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      final glowPaint = Paint()
        ..color = isOnPeriod ? AppColors.fireRed : AppColors.gold
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      canvas.drawCircle(endPoint, 8, glowPaint);

      final dotPaint = Paint()
        ..color = AppColors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(endPoint, 5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
