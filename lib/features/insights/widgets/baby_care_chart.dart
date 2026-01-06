import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/postpartum_models.dart';

class BabyCareChart extends StatelessWidget {
  final List<FeedingLog> feedingLogs;
  final List<DiaperLog> diaperLogs;
  final List<BabySleepLog> sleepLogs;
  final Color activeColor;

  const BabyCareChart({
    super.key,
    required this.feedingLogs,
    required this.diaperLogs,
    required this.sleepLogs,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    // Summary data for a pie chart or bar chart
    // Let's do a summary bar chart showing today's activities count
    
    final today = DateTime.now();
    final todayFeedings = feedingLogs.where((l) => _isSameDay(l.startTime, today)).length;
    final todayDiapers = diaperLogs.where((l) => _isSameDay(l.time, today)).length;
    final todaySleeps = sleepLogs.where((l) => _isSameDay(l.startTime, today)).length;

    if (todayFeedings == 0 && todayDiapers == 0 && todaySleeps == 0) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: Text('No tracking data for today yet', 
            style: AppTheme.bodySmall.copyWith(color: AppColors.gray600)),
      );
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(10),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceEvenly,
          maxY: 12,
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0: return _buildLabel('Feeds');
                    case 1: return _buildLabel('Diapers');
                    case 2: return _buildLabel('Sleep');
                    default: return const Text('');
                  }
                },
                reservedSize: 28,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 4,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: AppTheme.labelSmall.copyWith(color: AppColors.gray500),
                ),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            _buildGroup(0, todayFeedings.toDouble(), AppColors.royalBlue),
            _buildGroup(1, todayDiapers.toDouble(), AppColors.fireRed),
            _buildGroup(2, todaySleeps.toDouble(), AppColors.electricBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(text, style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10)),
    );
  }

  BarChartGroupData _buildGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 25,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 12,
            color: AppColors.gray800,
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
