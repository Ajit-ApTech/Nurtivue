import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/postpartum_models.dart';

class SleepLogScreen extends StatefulWidget {
  const SleepLogScreen({super.key});

  @override
  State<SleepLogScreen> createState() => _SleepLogScreenState();
}

class _SleepLogScreenState extends State<SleepLogScreen> {
  final Uuid _uuid = const Uuid();
  
  bool _isSleeping = false;
  DateTime? _sleepStart;
  Timer? _timer;
  int _elapsedMinutes = 0;
  String? _selectedQuality;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startSleep() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isSleeping = true;
      _sleepStart = DateTime.now();
      _elapsedMinutes = 0;
    });
    
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() {
        _elapsedMinutes++;
      });
    });
  }

  Future<void> _endSleep() async {
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    
    if (_sleepStart == null) return;
    
    final endTime = DateTime.now();
    final duration = endTime.difference(_sleepStart!).inMinutes;
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final postpartum = appState.activePostpartum;
    
    if (postpartum != null) {
      await appState.addBabySleepLog(BabySleepLog(
        id: _uuid.v4(),
        postpartumId: postpartum.id,
        date: DateTime.now(),
        startTime: _sleepStart!,
        endTime: endTime,
        durationMinutes: duration,
        quality: _selectedQuality,
        createdAt: DateTime.now(),
      ));
    }
    
    setState(() {
      _isSleeping = false;
      _sleepStart = null;
      _elapsedMinutes = 0;
      _selectedQuality = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sleep logged! 😴 Duration: ${_formatDuration(duration)}'),
          backgroundColor: AppColors.electricBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }

  String _formatTime(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Baby Sleep', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
              AppColors.electricBlue.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Sleep Timer Display
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: _isSleeping 
                        ? [AppColors.deepBlue, AppColors.navyBlue] 
                        : [AppColors.cardDark, AppColors.charcoal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: _isSleeping ? [
                    BoxShadow(
                      color: AppColors.electricBlue.withValues(alpha: 0.4),
                      blurRadius: 50,
                      spreadRadius: 10,
                    ),
                  ] : null,
                  border: Border.all(
                    color: _isSleeping 
                        ? AppColors.electricBlue 
                        : AppColors.electricBlue.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isSleeping ? Icons.bedtime_rounded : Icons.bedtime_outlined,
                      color: _isSleeping ? AppColors.gold : AppColors.electricBlue,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatTime(_elapsedMinutes),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      _isSleeping ? 'SLEEPING' : 'AWAKE',
                      style: AppTheme.titleSmall.copyWith(
                        color: _isSleeping ? AppColors.gold : AppColors.gray400,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Control Button
              SizedBox(
                width: double.infinity,
                height: 64,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isSleeping 
                          ? AppColors.goldGradient 
                          : AppColors.blueGradient,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSleeping ? AppColors.gold : AppColors.electricBlue).withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isSleeping ? _endSleep : _startSleep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _isSleeping ? Icons.alarm_on_rounded : Icons.bedtime_rounded,
                          color: _isSleeping ? AppColors.richBlack : AppColors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _isSleeping ? 'Baby Woke Up' : 'Baby Fell Asleep',
                          style: AppTheme.titleMedium.copyWith(
                            color: _isSleeping ? AppColors.richBlack : AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Quality selector (show when ending sleep)
              if (_isSleeping) ...[
                const SizedBox(height: 32),
                Text('Sleep Quality', style: AppTheme.labelLarge.copyWith(color: AppColors.gray400)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQualityButton('Poor', '😟', AppColors.fireRed),
                    _buildQualityButton('Fair', '😐', AppColors.flameOrange),
                    _buildQualityButton('Good', '😊', AppColors.gold),
                    _buildQualityButton('Great', '😴', AppColors.electricBlue),
                  ],
                ),
              ],
              
              const SizedBox(height: 40),
              
              // Today's Stats
              _buildTodayStats(),
              
              const SizedBox(height: 24),
              
              // Recent Sleep Sessions
              _buildRecentSessions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQualityButton(String label, String emoji, Color color) {
    final isSelected = _selectedQuality == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedQuality = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)]) : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.labelSmall.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayStats() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final today = DateTime.now();
        final todayLogs = appState.babySleepLogs.where((log) {
          return log.startTime.year == today.year &&
                 log.startTime.month == today.month &&
                 log.startTime.day == today.day;
        }).toList();
        
        final totalMinutes = todayLogs.fold<int>(0, (sum, log) => sum + (log.durationMinutes ?? 0));
        final napCount = todayLogs.length;
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.electricBlue.withValues(alpha: 0.2), AppColors.electricBlue.withValues(alpha: 0.1)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.today_rounded, color: AppColors.electricBlue, size: 20),
                  const SizedBox(width: 8),
                  Text("Today's Sleep", style: AppTheme.titleMedium.copyWith(color: AppColors.electricBlue)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem('Total Sleep', _formatDuration(totalMinutes), Icons.schedule_rounded, AppColors.gold),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem('Naps', '$napCount', Icons.bedtime_rounded, AppColors.electricBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatItem(
                      'Avg Nap', 
                      napCount > 0 ? _formatDuration(totalMinutes ~/ napCount) : '0m',
                      Icons.av_timer_rounded, 
                      AppColors.royalBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: AppTheme.titleMedium.copyWith(color: color)),
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
        ],
      ),
    );
  }

  Widget _buildRecentSessions() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final sessions = appState.babySleepLogs.take(5).toList();
        
        if (sessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(Icons.bedtime_outlined, color: AppColors.gray600, size: 40),
                const SizedBox(height: 12),
                Text('No sleep sessions logged', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray500)),
              ],
            ),
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Sleep', style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
            const SizedBox(height: 12),
            ...sessions.map((session) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppColors.blueGradient),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.bedtime_rounded, color: AppColors.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDuration(session.durationMinutes ?? 0),
                          style: AppTheme.titleMedium.copyWith(color: AppColors.white),
                        ),
                        Text(
                          '${DateFormat('h:mm a').format(session.startTime)} - ${session.endTime != null ? DateFormat('h:mm a').format(session.endTime!) : 'ongoing'}',
                          style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                        ),
                      ],
                    ),
                  ),
                  if (session.quality != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        session.quality!,
                        style: AppTheme.labelSmall.copyWith(color: AppColors.gold),
                      ),
                    ),
                ],
              ),
            )),
          ],
        );
      },
    );
  }
}
