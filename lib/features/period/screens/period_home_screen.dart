import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/period_models.dart';
import '../widgets/cycle_ring_widget.dart';
import '../widgets/quick_log_card.dart';
import '../widgets/period_info_card.dart';
import '../widgets/symptoms_card.dart';
import 'package:uuid/uuid.dart';
import 'symptom_log_screen.dart';
import 'daily_log_screen.dart';
import 'log_history_screen.dart';
import 'pill_reminder_screen.dart';
import 'package:flutter/services.dart';

class PeriodHomeScreen extends StatelessWidget {
  const PeriodHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          backgroundColor: AppColors.richBlack,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.richBlack,
                  AppColors.charcoal,
                  AppColors.fireRed.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildAppBar(context)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: CycleRingWidget(
                        currentCycleDay: appState.currentCycleDay,
                        averageCycleLength: appState.averageCycleLength.round(),
                        isOnPeriod: appState.isOnPeriod,
                        prediction: appState.nextPeriodPrediction,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: QuickLogCard(
                        isOnPeriod: appState.isOnPeriod,
                        onStartPeriod: () => _showLogPeriodSheet(context, appState),
                        onEndPeriod: () => _endPeriod(context, appState),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: PeriodInfoCard(
                        lastPeriodLog: appState.lastPeriodLog,
                        prediction: appState.nextPeriodPrediction,
                        averageCycleLength: appState.averageCycleLength,
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SymptomsCard(
                        onSymptomTap: (symptom) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SymptomLogScreen(date: DateTime.now()),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (appState.nextPeriodPrediction?.fertileWindowStart != null) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildFertileWindowCard(appState),
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  // Quick Actions Section
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildQuickActionsCard(context),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final now = DateTime.now();
    final greeting = _getGreeting();
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppTheme.headlineMedium.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, MMMM d').format(now),
                style: AppTheme.bodyMedium.copyWith(color: AppColors.gold),
              ),
            ],
          ),
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.fireGradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.fireRed.withValues(alpha: 0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(Icons.notifications_outlined, color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFertileWindowCard(AppStateProvider appState) {
    final prediction = appState.nextPeriodPrediction!;
    final fertileStart = prediction.fertileWindowStart!;
    final fertileEnd = prediction.fertileWindowEnd!;
    final ovulation = prediction.estimatedOvulationDate;
    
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
                child: const Icon(Icons.spa_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Fertility Window', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildFertileInfo(
                  'Window Start',
                  DateFormat('MMM d').format(fertileStart),
                  AppColors.royalBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFertileInfo(
                  'Window End',
                  DateFormat('MMM d').format(fertileEnd),
                  AppColors.electricBlue,
                ),
              ),
            ],
          ),
          if (ovulation != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_rounded, color: AppColors.gold, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Est. Ovulation: ${DateFormat('MMM d').format(ovulation)}',
                    style: AppTheme.bodyMedium.copyWith(color: AppColors.gold),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFertileInfo(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 4),
          Text(value, style: AppTheme.titleMedium.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gray700),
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
                child: Icon(Icons.dashboard_rounded, color: AppColors.richBlack, size: 18),
              ),
              const SizedBox(width: 12),
              Text('Quick Actions', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  context,
                  'Daily Log',
                  Icons.edit_calendar_rounded,
                  AppColors.electricBlue,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DailyLogScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  context,
                  'History',
                  Icons.history_rounded,
                  AppColors.gold,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LogHistoryScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  context,
                  'Pill',
                  Icons.medication_rounded,
                  AppColors.royalBlue,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PillReminderScreen()),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning! 🌅';
    if (hour < 17) return 'Good Afternoon! ☀️';
    return 'Good Evening! 🌙';
  }

  void _showLogPeriodSheet(BuildContext context, AppStateProvider appState) {
    DateTime selectedDate = DateTime.now();
    FlowIntensity selectedFlow = FlowIntensity.medium;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: AppColors.fireRed.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gray600,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.fireGradient),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.water_drop_rounded, color: AppColors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text('Log Period Start', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Start Date', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 60)),
                      lastDate: DateTime.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.dark(
                              primary: AppColors.fireRed,
                              surface: AppColors.cardDark,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.charcoal,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.fireRed.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, color: AppColors.fireRed, size: 20),
                        const SizedBox(width: 12),
                        Text(DateFormat('MMMM d, yyyy').format(selectedDate),
                            style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                        const Spacer(),
                        Icon(Icons.chevron_right_rounded, color: AppColors.gray500),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Flow Intensity', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
                const SizedBox(height: 12),
                Row(
                  children: FlowIntensity.values.map((flow) {
                    final isSelected = selectedFlow == flow;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedFlow = flow),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: isSelected 
                                ? LinearGradient(colors: [_getFlowColor(flow), _getFlowColor(flow).withValues(alpha: 0.8)])
                                : null,
                            color: isSelected ? null : AppColors.charcoal,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? _getFlowColor(flow) : AppColors.gray600,
                            ),
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: _getFlowColor(flow).withValues(alpha: 0.4),
                                blurRadius: 10,
                              ),
                            ] : null,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.water_drop_rounded,
                                color: isSelected ? AppColors.white : _getFlowColor(flow),
                                size: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                flow.name[0].toUpperCase() + flow.name.substring(1),
                                style: AppTheme.labelSmall.copyWith(
                                  color: isSelected ? AppColors.white : AppColors.gray400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppColors.fireGradient),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.fireRed.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final log = PeriodLog(
                          id: const Uuid().v4(),
                          periodStartDate: selectedDate,
                          flowIntensity: selectedFlow,
                          createdAt: now,
                          updatedAt: now,
                        );
                        appState.addPeriodLog(log);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text('Start Logging 🔥', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                    ),
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _endPeriod(BuildContext context, AppStateProvider appState) {
    final lastLog = appState.lastPeriodLog;
    if (lastLog != null && lastLog.isOngoing) {
      final updatedLog = lastLog.copyWith(
        periodEndDate: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      appState.updatePeriodLog(updatedLog);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Period ended successfully! 🎉'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _getFlowColor(FlowIntensity flow) {
    switch (flow) {
      case FlowIntensity.spotting: return AppColors.tangerine;
      case FlowIntensity.light: return AppColors.flameOrange;
      case FlowIntensity.medium: return AppColors.fireRed;
      case FlowIntensity.heavy: return AppColors.crimson;
      case FlowIntensity.veryHeavy: return AppColors.maroonDark;
    }
  }
}
