import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/pregnancy_models.dart';
import 'kick_counter_screen.dart';
import 'contraction_timer_screen.dart';
import 'weight_tracker_screen.dart';

class PregnancyHomeScreen extends StatelessWidget {
  const PregnancyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final pregnancy = appState.activePregnancy;
        
        if (pregnancy == null) {
          return _buildSetupScreen(context, appState);
        }
        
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
                  AppColors.royalBlue.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildAppBar(context, pregnancy)),
                  SliverToBoxAdapter(child: _buildWeekProgress(pregnancy)),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildBabySizeCard(pregnancy),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildQuickActions(context),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildTrimesterCard(pregnancy),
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

  Widget _buildSetupScreen(BuildContext context, AppStateProvider appState) {
    DateTime selectedLMP = DateTime.now().subtract(const Duration(days: 28));
    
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
              AppColors.royalBlue.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.blueGradient),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.royalBlue.withValues(alpha: 0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.child_care_rounded, size: 60, color: AppColors.white),
                ),
                const SizedBox(height: 32),
                Text('Start Your Pregnancy Journey', 
                    style: AppTheme.headlineMedium.copyWith(color: AppColors.white),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('Track your baby\'s development week by week', 
                    style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400),
                    textAlign: TextAlign.center),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, color: AppColors.royalBlue),
                          const SizedBox(width: 12),
                          Text('Last Menstrual Period', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      StatefulBuilder(
                        builder: (context, setState) => GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedLMP,
                              firstDate: DateTime.now().subtract(const Duration(days: 280)),
                              lastDate: DateTime.now(),
                              builder: (context, child) => Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.dark(primary: AppColors.royalBlue, surface: AppColors.cardDark),
                                ),
                                child: child!,
                                ),
                            );
                            if (date != null) setState(() => selectedLMP = date);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.charcoal,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.5)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(DateFormat('MMMM d, yyyy').format(selectedLMP),
                                    style: AppTheme.titleMedium.copyWith(color: AppColors.royalBlue)),
                                const SizedBox(width: 8),
                                Icon(Icons.edit_rounded, color: AppColors.royalBlue, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppColors.blueGradient),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.royalBlue.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => appState.startPregnancy(selectedLMP),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text('Begin Tracking 💙', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Pregnancy pregnancy) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Week ${pregnancy.currentWeek}', style: AppTheme.headlineLarge.copyWith(color: AppColors.white)),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(colors: AppColors.blueGradient).createShader(bounds),
                child: Text('of your pregnancy', style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.goldGradient),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 15),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.event_rounded, color: AppColors.richBlack, size: 18),
                const SizedBox(width: 6),
                Text('${pregnancy.daysUntilDue}d left', 
                    style: AppTheme.labelMedium.copyWith(color: AppColors.richBlack, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekProgress(Pregnancy pregnancy) {
    final progress = pregnancy.currentWeek / 40;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(color: AppColors.royalBlue.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(colors: AppColors.blueGradient).createShader(bounds),
                      child: Text('${(progress * 100).round()}%', 
                          style: AppTheme.displaySmall.copyWith(color: AppColors.white, fontWeight: FontWeight.bold)),
                    ),
                    Text('Complete', style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.5)),
                  ),
                  child: Text(pregnancy.currentTrimester.name.toUpperCase(),
                      style: AppTheme.labelMedium.copyWith(color: AppColors.royalBlue)),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Container(height: 12, color: AppColors.charcoal),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 12,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: AppColors.blueGradient),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Due: ${DateFormat('MMM d, yyyy').format(pregnancy.activeDueDate)}',
                    style: AppTheme.bodySmall.copyWith(color: AppColors.gold)),
                Text('Week 40', style: AppTheme.bodySmall.copyWith(color: AppColors.gray500)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBabySizeCard(Pregnancy pregnancy) {
    final week = pregnancy.currentWeek;
    final babySize = AppConstants.babySizeByWeek[week] ?? 'a tiny miracle';
    
    return Container(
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
            width: 70, height: 70,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.goldGradient),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 15)],
            ),
            child: Icon(Icons.child_friendly_rounded, color: AppColors.richBlack, size: 35),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Baby is the size of', style: AppTheme.labelMedium.copyWith(color: AppColors.gray400)),
                const SizedBox(height: 4),
                Text(babySize.toString(), style: AppTheme.titleLarge.copyWith(color: AppColors.gold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickAction('Kick Count', Icons.sports_handball_rounded, AppColors.royalBlue),
      _QuickAction('Contraction', Icons.timer_rounded, AppColors.fireRed),
      _QuickAction('Weight', Icons.monitor_weight_rounded, AppColors.gold),
      _QuickAction('Photo', Icons.camera_alt_rounded, AppColors.electricBlue),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
        const SizedBox(height: 12),
        Row(
          children: actions.map((action) => Expanded(
            child: GestureDetector(
              onTap: () {
                Widget screen;
                switch (action.label) {
                  case 'Kick Count':
                    screen = const KickCounterScreen();
                    break;
                  case 'Contraction':
                    screen = const ContractionTimerScreen();
                    break;
                  case 'Weight':
                    screen = const WeightTrackerScreen();
                    break;
                  default:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${action.label} coming soon!'), backgroundColor: action.color),
                    );
                    return;
                }
                Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: action.color.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [action.color, action.color.withValues(alpha: 0.7)]),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: action.color.withValues(alpha: 0.4), blurRadius: 10)],
                      ),
                      child: Icon(action.icon, color: AppColors.white, size: 22),
                    ),
                    const SizedBox(height: 10),
                    Text(action.label, style: AppTheme.labelSmall.copyWith(color: AppColors.white)),
                  ],
                ),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildTrimesterCard(Pregnancy pregnancy) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.2)),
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
                child: Icon(Icons.info_outline_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('${pregnancy.currentTrimester.name} Trimester', 
                  style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Text('Your baby is growing rapidly. Stay hydrated and rest well!', 
              style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Tip: Eat small, frequent meals to manage nausea.',
                      style: AppTheme.bodySmall.copyWith(color: AppColors.gold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  _QuickAction(this.label, this.icon, this.color);
}
