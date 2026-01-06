import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/period_models.dart';

class CycleChart extends StatelessWidget {
  final List<PeriodLog> logs;
  final Color activeColor;

  const CycleChart({
    super.key,
    required this.logs,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    if (logs.length < 2) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: Text('Log more cycles to see trends', 
            style: AppTheme.bodySmall.copyWith(color: AppColors.gray600)),
      );
    }

    // Sort logs by date ascending
    final sortedLogs = List<PeriodLog>.from(logs)..sort((a, b) => a.periodStartDate.compareTo(b.periodStartDate));
    
    final List<BarChartGroupData> barGroups = [];
    final List<double> cycleLengths = [];

    for (int i = 0; i < sortedLogs.length - 1; i++) {
      final current = sortedLogs[i + 1].periodStartDate;
      final previous = sortedLogs[i].periodStartDate;
      final cycleDays = current.difference(previous).inDays.toDouble();
      
      cycleLengths.add(cycleDays);
      
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: cycleDays,
              gradient: LinearGradient(
                colors: [activeColor, activeColor.withValues(alpha: 0.6)],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 16,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 40,
                color: AppColors.gray800,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.only(top: 10),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 45,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.cardDark,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toInt()} days',
                  AppTheme.labelSmall.copyWith(color: activeColor, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < sortedLogs.length - 1) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        DateFormat('MMM').format(sortedLogs[index + 1].periodStartDate),
                        style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
                reservedSize: 28,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 10,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: barGroups,
        ),
      ),
    );
  }
}
