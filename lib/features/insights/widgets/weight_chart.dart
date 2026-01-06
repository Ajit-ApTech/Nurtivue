import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/additional_models.dart';


class WeightChart extends StatelessWidget {
  final List<WeightLog> logs;
  final Color activeColor;

  const WeightChart({
    super.key,
    required this.logs,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text('Add weight entries to see trends', 
            style: AppTheme.bodySmall.copyWith(color: AppColors.gray600)),
      );
    }

    // Sort logs by date
    final sortedLogs = List<WeightLog>.from(logs)..sort((a, b) => a.date.compareTo(b.date));
    
    // Take last 7 entries for better visibility
    final displayLogs = sortedLogs.length > 7 ? sortedLogs.sublist(sortedLogs.length - 7) : sortedLogs;

    final List<FlSpot> spots = [];
    double minY = sortedLogs.first.weight;
    double maxY = sortedLogs.first.weight;

    for (int i = 0; i < displayLogs.length; i++) {
      final weight = displayLogs[i].weight;
      spots.add(FlSpot(i.toDouble(), weight));
      if (weight < minY) minY = weight;
      if (weight > maxY) maxY = weight;
    }

    // Add some padding to Y axis
    minY = (minY - 2).floorToDouble();
    maxY = (maxY + 2).ceilToDouble();

    return Container(
      height: 220,
      padding: const EdgeInsets.only(top: 20, right: 20, left: 0, bottom: 0),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.gray800.withValues(alpha: 0.5),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < displayLogs.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        DateFormat('MM/dd').format(displayLogs[index].date),
                        style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10),
                  );
                },
                reservedSize: 30,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (displayLogs.length - 1).toDouble(),
          minY: minY,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              gradient: LinearGradient(colors: [activeColor, AppColors.white]),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: activeColor,
                  strokeWidth: 2,
                  strokeColor: AppColors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [activeColor.withValues(alpha: 0.3), activeColor.withValues(alpha: 0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
