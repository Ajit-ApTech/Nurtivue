import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/postpartum_models.dart';
import 'package:intl/intl.dart';

class FeedingLogScreen extends StatefulWidget {
  const FeedingLogScreen({super.key});

  @override
  State<FeedingLogScreen> createState() => _FeedingLogScreenState();
}

class _FeedingLogScreenState extends State<FeedingLogScreen> with SingleTickerProviderStateMixin {
  final Uuid _uuid = const Uuid();
  late TabController _tabController;
  
  // Timer state
  bool _isTimerRunning = false;
  DateTime? _timerStart;
  Timer? _timer;
  int _elapsedSeconds = 0;
  String _selectedSide = 'left';
  
  // Bottle feeding
  final TextEditingController _amountController = TextEditingController();
  FeedingType _selectedType = FeedingType.breastfeeding;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _startTimer() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isTimerRunning = true;
      _timerStart = DateTime.now();
      _elapsedSeconds = 0;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  Future<void> _stopTimer() async {
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    
    if (_timerStart == null) return;
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final postpartum = appState.activePostpartum;
    
    if (postpartum != null) {
      await appState.addFeedingLog(FeedingLog(
        id: _uuid.v4(),
        postpartumId: postpartum.id,
        date: DateTime.now(),
        feedingType: FeedingType.breastfeeding,
        startTime: _timerStart!,
        endTime: DateTime.now(),
        durationMinutes: (_elapsedSeconds / 60).ceil(),
        side: _selectedSide,
        createdAt: DateTime.now(),
      ));
    }
    
    setState(() {
      _isTimerRunning = false;
      _timerStart = null;
      _elapsedSeconds = 0;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Feeding logged! 🍼'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _logBottleFeeding() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: AppColors.fireRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final postpartum = appState.activePostpartum;
    
    if (postpartum != null) {
      await appState.addFeedingLog(FeedingLog(
        id: _uuid.v4(),
        postpartumId: postpartum.id,
        date: DateTime.now(),
        feedingType: _selectedType,
        startTime: DateTime.now(),
        amountMl: amount,
        createdAt: DateTime.now(),
      ));
    }
    
    _amountController.clear();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bottle feeding logged! 🍼'),
          backgroundColor: AppColors.royalBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Feeding Log', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
        backgroundColor: AppColors.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.gray500,
          tabs: const [
            Tab(text: 'Breastfeeding', icon: Icon(Icons.child_care_rounded)),
            Tab(text: 'Bottle', icon: Icon(Icons.local_drink_rounded)),
          ],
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
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildBreastfeedingTab(),
            _buildBottleTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildBreastfeedingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Timer Display
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: _isTimerRunning 
                    ? AppColors.goldGradient 
                    : [AppColors.cardDark, AppColors.charcoal],
              ),
              boxShadow: _isTimerRunning ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.4),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ] : null,
              border: Border.all(
                color: _isTimerRunning ? AppColors.gold : AppColors.gold.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatTime(_elapsedSeconds),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: _isTimerRunning ? AppColors.richBlack : AppColors.white,
                  ),
                ),
                Text(
                  _isTimerRunning ? 'FEEDING' : 'READY',
                  style: AppTheme.titleSmall.copyWith(
                    color: _isTimerRunning ? AppColors.richBlack : AppColors.gray400,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Side Selector
          Text('Side', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSideButton('left', 'Left', Icons.arrow_back_rounded),
              const SizedBox(width: 20),
              _buildSideButton('right', 'Right', Icons.arrow_forward_rounded),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Control Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isTimerRunning ? [AppColors.fireRed, AppColors.flameOrange] : AppColors.goldGradient,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (_isTimerRunning ? AppColors.fireRed : AppColors.gold).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isTimerRunning ? _stopTimer : _startTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isTimerRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      color: AppColors.richBlack,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isTimerRunning ? 'Stop Feeding' : 'Start Feeding',
                      style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Recent Feedings
          _buildRecentFeedings(),
        ],
      ),
    );
  }

  Widget _buildSideButton(String side, String label, IconData icon) {
    final isSelected = _selectedSide == side;
    return GestureDetector(
      onTap: () => setState(() => _selectedSide = side),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? const LinearGradient(colors: AppColors.goldGradient) : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.gold : AppColors.gray600,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppColors.richBlack : AppColors.gold, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.richBlack : AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type Selector
          Text('Feeding Type', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTypeButton(
                  FeedingType.bottleFormula,
                  'Formula',
                  Icons.science_rounded,
                  AppColors.royalBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTypeButton(
                  FeedingType.bottlePumped,
                  'Pumped',
                  Icons.water_drop_rounded,
                  AppColors.gold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          // Amount Input
          Text('Amount (ml)', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
            ),
            child: TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: AppTheme.titleLarge.copyWith(color: AppColors.white),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0',
                hintStyle: AppTheme.titleLarge.copyWith(color: AppColors.gray600),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                suffixText: 'ml',
                suffixStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray400),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Quick Amount Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [30, 60, 90, 120, 150, 180].map((amount) {
              return GestureDetector(
                onTap: () => _amountController.text = amount.toString(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
                  ),
                  child: Text('${amount}ml', style: AppTheme.labelMedium.copyWith(color: AppColors.royalBlue)),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 32),
          
          // Log Button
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
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _logBottleFeeding,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('Log Feeding 🍼', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          _buildRecentFeedings(),
        ],
      ),
    );
  }

  Widget _buildTypeButton(FeedingType type, String label, IconData icon, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)]) : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppColors.white : color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentFeedings() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final feedings = appState.feedingLogs.take(5).toList();
        
        if (feedings.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(Icons.restaurant_rounded, color: AppColors.gray600, size: 40),
                const SizedBox(height: 12),
                Text('No feedings logged yet', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray500)),
              ],
            ),
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Feedings', style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
            const SizedBox(height: 12),
            ...feedings.map((feeding) {
              final isBreast = feeding.feedingType == FeedingType.breastfeeding;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isBreast 
                        ? AppColors.gold.withValues(alpha: 0.2) 
                        : AppColors.royalBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isBreast ? AppColors.goldGradient : AppColors.blueGradient,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isBreast ? Icons.child_care_rounded : Icons.local_drink_rounded,
                        color: isBreast ? AppColors.richBlack : AppColors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBreast 
                                ? 'Breastfeeding (${feeding.side ?? 'N/A'})' 
                                : feeding.feedingType.name,
                            style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                          ),
                          Text(
                            isBreast 
                                ? '${feeding.durationMinutes ?? 0} min' 
                                : '${feeding.amountMl?.toInt() ?? 0} ml',
                            style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      DateFormat('h:mm a').format(feeding.startTime),
                      style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
