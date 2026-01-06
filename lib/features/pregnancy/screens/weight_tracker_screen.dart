import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/additional_models.dart';

class WeightTrackerScreen extends StatefulWidget {
  const WeightTrackerScreen({super.key});

  @override
  State<WeightTrackerScreen> createState() => _WeightTrackerScreenState();
}

class _WeightTrackerScreenState extends State<WeightTrackerScreen> {
  final Uuid _uuid = const Uuid();
  final TextEditingController _weightController = TextEditingController();
  
  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveWeight() async {
    final weight = double.tryParse(_weightController.text);
    if (weight == null || weight <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight'), backgroundColor: AppColors.fireRed),
      );
      return;
    }
    
    HapticFeedback.mediumImpact();
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final pregnancy = appState.activePregnancy;
    
    if (pregnancy != null) {
      await appState.addWeightLog(WeightLog(
        id: _uuid.v4(),
        pregnancyId: pregnancy.id,
        date: DateTime.now(),
        weight: weight,
        unit: 'kg',
        createdAt: DateTime.now(),
      ));
    }
    
    if (!mounted) return;
    
    _weightController.clear();
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Weight of $weight kg logged! ⚖️'),
        backgroundColor: AppColors.gold,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Weight Tracker', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
        backgroundColor: AppColors.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.richBlack,
              AppColors.charcoal,
              AppColors.gold.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Range Info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.goldGradient),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.monitor_weight_rounded, color: AppColors.richBlack, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recommended Gain', style: AppTheme.titleSmall.copyWith(color: AppColors.white)),
                          const SizedBox(height: 4),
                          Text('11.5 - 16.0 kg total', style: AppTheme.bodySmall.copyWith(color: AppColors.gold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Chart Placeholder or Real Chart
              _buildChartArea(),
              
              const SizedBox(height: 32),
              
              // Add New Entry
              Text('Log New Weight', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: AppTheme.displaySmall.copyWith(color: AppColors.white),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: '00.0',
                        hintStyle: AppTheme.displaySmall.copyWith(color: AppColors.gray600),
                        suffixText: 'kg',
                        suffixStyle: AppTheme.titleLarge.copyWith(color: AppColors.gray400),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: AppColors.goldGradient),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 6)),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _saveWeight,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Add Entry ⚖️', style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // History
              Text('Weight History', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 12),
              _buildWeightHistory(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChartArea() {
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.1)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart_rounded, color: AppColors.gold, size: 48),
            const SizedBox(height: 12),
            Text('Weight Progress Chart', style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
            Text('Coming soon in the next update!', style: AppTheme.labelSmall.copyWith(color: AppColors.gray600)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightHistory() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final logs = appState.weightLogs.take(10).toList();
        
        if (logs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('No entries yet. Start tracking to see progress.', 
                  style: AppTheme.bodySmall.copyWith(color: AppColors.gray600),
                  textAlign: TextAlign.center),
            ),
          );
        }
        
        return Column(
          children: logs.map((log) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('MMMM d, yyyy').format(log.date), style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
                    Text('Week ${_getWeekAtDate(log.date, appState)}', style: AppTheme.labelSmall.copyWith(color: AppColors.gray500)),
                  ],
                ),
                Text('${log.weight} ${log.unit}', style: AppTheme.titleMedium.copyWith(color: AppColors.gold)),
              ],
            ),
          )).toList(),
        );
      },
    );
  }

  int _getWeekAtDate(DateTime date, AppStateProvider appState) {
    if (appState.activePregnancy == null) return 0;
    final diff = date.difference(appState.activePregnancy!.lmpDate).inDays;
    return (diff / 7).ceil();
  }
}
