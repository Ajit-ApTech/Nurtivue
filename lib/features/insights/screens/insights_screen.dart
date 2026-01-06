import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../widgets/weight_chart.dart';
import '../widgets/cycle_chart.dart';
import '../widgets/baby_care_chart.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final activeColor = _getActiveColor(appState.currentMode);
        
        return Scaffold(
          backgroundColor: AppColors.richBlack,
          appBar: AppBar(
            title: Text('Insights', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
            backgroundColor: AppColors.richBlack,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsCard(appState, activeColor),
                const SizedBox(height: 24),
                _buildVisualizationSection(appState, activeColor),
                const SizedBox(height: 24),
                _buildCycleHistoryCard(appState, activeColor),
                const SizedBox(height: 24),
                _buildPredictionCard(appState, activeColor),
                const SizedBox(height: 20),
                _buildExportCard(context, appState, activeColor),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsCard(AppStateProvider appState, Color activeColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [activeColor, activeColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: activeColor.withValues(alpha: 0.4),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_rounded, color: AppColors.white, size: 24),
              const SizedBox(width: 10),
              Text('Your Stats', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('${appState.periodLogs.length}', 'Cycles', AppColors.white),
              Container(width: 1, height: 40, color: AppColors.white.withValues(alpha: 0.3)),
              _buildStatItem('${appState.averageCycleLength.round()}d', 'Avg Cycle', AppColors.white),
              Container(width: 1, height: 40, color: AppColors.white.withValues(alpha: 0.3)),
              _buildStatItem('${appState.userProfile?.defaultPeriodLength ?? 5}d', 'Avg Period', AppColors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: AppTheme.displaySmall.copyWith(color: color, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: AppTheme.labelSmall.copyWith(color: color.withValues(alpha: 0.8))),
      ],
    );
  }

  Widget _buildVisualizationSection(AppStateProvider appState, Color activeColor) {
    String title;
    Widget chart;

    switch (appState.currentMode) {
      case UserMode.pregnancy:
        title = 'Weight Gain Trends';
        chart = WeightChart(logs: appState.weightLogs, activeColor: activeColor);
        break;
      case UserMode.postpartum:
        title = 'Daily Care Summary';
        chart = BabyCareChart(
          feedingLogs: appState.feedingLogs,
          diaperLogs: appState.diaperLogs,
          sleepLogs: appState.babySleepLogs,
          activeColor: activeColor,
        );
        break;
      default:
        title = 'Cycle Length Trends';
        chart = CycleChart(logs: appState.periodLogs, activeColor: activeColor);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              Icon(Icons.query_stats_rounded, color: activeColor, size: 20),
            ],
          ),
          const SizedBox(height: 20),
          chart,
        ],
      ),
    );
  }

  Widget _buildCycleHistoryCard(AppStateProvider appState, Color activeColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: activeColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [activeColor, activeColor.withValues(alpha: 0.7)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.timeline_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Cycle History', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          if (appState.periodLogs.isEmpty)
            Text('No cycles logged yet. Start tracking to see your history!', 
                style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400))
          else
            ...appState.periodLogs.take(5).map((log) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [AppColors.fireRed, AppColors.flameOrange]),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('${_formatDate(log.periodStartDate)}${log.periodEndDate != null ? ' - ${_formatDate(log.periodEndDate!)}' : ' (ongoing)'}',
                        style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('${log.periodDuration}d', 
                        style: AppTheme.labelMedium.copyWith(color: activeColor)),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(AppStateProvider appState, Color activeColor) {
    final prediction = appState.nextPeriodPrediction;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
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
                child: Icon(Icons.auto_awesome_rounded, color: AppColors.richBlack, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Predictions', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          if (prediction == null)
            Text('Log at least 2 cycles to get predictions', 
                style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400))
          else
            Column(
              children: [
                _buildPredictionRow('Next Period', _formatDate(prediction.expectedStartDate), AppColors.fireRed),
                if (prediction.estimatedOvulationDate != null)
                  _buildPredictionRow('Est. Ovulation', _formatDate(prediction.estimatedOvulationDate!), AppColors.royalBlue),
                _buildPredictionRow('Confidence', prediction.confidenceLevel.name.toUpperCase(), AppColors.gold),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPredictionRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: valueColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(value, style: AppTheme.titleSmall.copyWith(color: valueColor)),
          ),
        ],
      ),
    );
  }

  Widget _buildExportCard(BuildContext context, AppStateProvider appState, Color activeColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.blueGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.file_download_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Export Data', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Generate a report for your healthcare provider', 
              style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppColors.blueGradient),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.royalBlue.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Export feature coming soon!'),
                      backgroundColor: AppColors.royalBlue,
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.white),
                label: Text('Export as PDF', style: TextStyle(color: AppColors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Color _getActiveColor(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy: return AppColors.royalBlue;
      case UserMode.postpartum: return AppColors.gold;
      default: return AppColors.fireRed;
    }
  }
}
