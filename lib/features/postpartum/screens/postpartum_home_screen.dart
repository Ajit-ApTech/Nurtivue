import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../shared/screens/mood_check_screen.dart';
import 'feeding_log_screen.dart';
import 'diaper_log_screen.dart';
import 'sleep_log_screen.dart';

class PostpartumHomeScreen extends StatelessWidget {
  const PostpartumHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final postpartum = appState.activePostpartum;
        
        if (postpartum == null) {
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
                  AppColors.gold.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildAppBar(postpartum)),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildRecoveryCard(postpartum),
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
                      child: _buildMentalHealthCard(context),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildBabyCareCard(context),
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
    DateTime selectedDate = DateTime.now();
    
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
              AppColors.gold.withValues(alpha: 0.1),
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
                    gradient: const LinearGradient(colors: AppColors.goldGradient),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 40, offset: const Offset(0, 15)),
                    ],
                  ),
                  child: Icon(Icons.healing_rounded, size: 60, color: AppColors.richBlack),
                ),
                const SizedBox(height: 32),
                Text('Postpartum Recovery', 
                    style: AppTheme.headlineMedium.copyWith(color: AppColors.white),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text('Track your recovery and baby care', 
                    style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400),
                    textAlign: TextAlign.center),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.cake_rounded, color: AppColors.gold),
                          const SizedBox(width: 12),
                          Text('Baby\'s Birth Date', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      StatefulBuilder(
                        builder: (context, setState) => GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 180)),
                              lastDate: DateTime.now(),
                              builder: (context, child) => Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.dark(primary: AppColors.gold, surface: AppColors.cardDark),
                                ),
                                child: child!,
                              ),
                            );
                            if (date != null) setState(() => selectedDate = date);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.charcoal,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(DateFormat('MMMM d, yyyy').format(selectedDate),
                                    style: AppTheme.titleMedium.copyWith(color: AppColors.gold)),
                                const SizedBox(width: 8),
                                Icon(Icons.edit_rounded, color: AppColors.gold, size: 18),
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
                      gradient: const LinearGradient(colors: AppColors.goldGradient),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () => appState.startPostpartum(selectedDate),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Text('Start Recovery Journey ✨', 
                          style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack)),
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

  Widget _buildAppBar(dynamic postpartum) {
    final daysSinceBirth = DateTime.now().difference(postpartum.deliveryDate).inDays;
    final weeks = daysSinceBirth ~/ 7;
    final days = daysSinceBirth % 7;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Day $daysSinceBirth', style: AppTheme.headlineLarge.copyWith(color: AppColors.white)),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(colors: AppColors.goldGradient).createShader(bounds),
                child: Text('$weeks weeks, $days days postpartum', style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.goldGradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 15)],
            ),
            child: Icon(Icons.favorite_rounded, color: AppColors.richBlack, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryCard(dynamic postpartum) {
    final currentPhase = postpartum.currentPhase;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gold, AppColors.metallicGold],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: 0.4), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, color: AppColors.richBlack, size: 24),
              const SizedBox(width: 10),
              Text('Recovery Phase', style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack)),
            ],
          ),
          const SizedBox(height: 16),
          Text(currentPhase.name.toUpperCase(), 
              style: AppTheme.headlineMedium.copyWith(color: AppColors.richBlack, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Your body is healing beautifully. Remember to rest and accept help!',
              style: AppTheme.bodyMedium.copyWith(color: AppColors.richBlack.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickAction('Feeding', Icons.restaurant_rounded, AppColors.royalBlue),
      _QuickAction('Diaper', Icons.change_circle_outlined, AppColors.fireRed),
      _QuickAction('Sleep', Icons.bedtime_rounded, AppColors.electricBlue),
      _QuickAction('Pump', Icons.water_drop_rounded, AppColors.flameOrange),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Baby Tracking', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
        const SizedBox(height: 12),
        Row(
          children: actions.map((action) => Expanded(
            child: GestureDetector(
              onTap: () {
                Widget screen;
                switch (action.label) {
                  case 'Feeding':
                    screen = const FeedingLogScreen();
                    break;
                  case 'Diaper':
                    screen = const DiaperLogScreen();
                    break;
                  case 'Sleep':
                    screen = const SleepLogScreen();
                    break;
                  default:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${action.label} log coming soon!'), backgroundColor: action.color),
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

  Widget _buildMentalHealthCard(BuildContext context) {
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
                child: Icon(Icons.psychology_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Mental Health Check', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Text('How are you feeling today?', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMoodButton(context, '😊', 'Great', AppColors.gold),
              _buildMoodButton(context, '🙂', 'Good', AppColors.royalBlue),
              _buildMoodButton(context, '😐', 'Okay', AppColors.flameOrange),
              _buildMoodButton(context, '😔', 'Low', AppColors.fireRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoodButton(BuildContext context, String emoji, String label, Color color) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const MoodCheckScreen()),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTheme.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _buildBabyCareCard(BuildContext context) {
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
                child: Icon(Icons.child_care_rounded, color: AppColors.richBlack, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Mom & Baby Care', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.lightbulb_rounded, color: AppColors.gold, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Remember: It\'s okay to ask for help. You\'re doing amazing! 💛',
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
