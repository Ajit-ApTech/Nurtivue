import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/period_models.dart';

class PeriodInfoCard extends StatelessWidget {
  final PeriodLog? lastPeriodLog;
  final PeriodPrediction? prediction;
  final double averageCycleLength;

  const PeriodInfoCard({
    super.key,
    this.lastPeriodLog,
    this.prediction,
    required this.averageCycleLength,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.goldGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.insights_rounded, color: AppColors.richBlack, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Cycle Insights', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Last Period',
                  lastPeriodLog != null 
                      ? DateFormat('MMM d').format(lastPeriodLog!.periodStartDate)
                      : 'No data',
                  AppColors.fireRed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  'Next Period',
                  prediction != null 
                      ? DateFormat('MMM d').format(prediction!.expectedStartDate)
                      : 'Log more',
                  AppColors.flameOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'Avg Cycle',
                  '${averageCycleLength.round()} days',
                  AppColors.royalBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildConfidenceItem(prediction?.confidenceLevel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 6),
          Text(value, style: AppTheme.titleMedium.copyWith(color: accentColor)),
        ],
      ),
    );
  }

  Widget _buildConfidenceItem(ConfidenceLevel? level) {
    final color = _getConfidenceColor(level);
    final label = level?.name.toUpperCase() ?? 'N/A';
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Confidence', style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                level == ConfidenceLevel.high ? Icons.verified_rounded : Icons.trending_up_rounded,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(label, style: AppTheme.titleSmall.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Color _getConfidenceColor(ConfidenceLevel? level) {
    switch (level) {
      case ConfidenceLevel.high:
        return AppColors.gold;
      case ConfidenceLevel.medium:
        return AppColors.flameOrange;
      case ConfidenceLevel.low:
        return AppColors.gray500;
      default:
        return AppColors.gray500;
    }
  }
}
