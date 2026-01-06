import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/pregnancy_models.dart';

class ContractionTimerScreen extends StatefulWidget {
  const ContractionTimerScreen({super.key});

  @override
  State<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends State<ContractionTimerScreen> {
  final Uuid _uuid = const Uuid();
  
  bool _isContracting = false;
  DateTime? _contractionStart;
  Timer? _timer;
  int _elapsedSeconds = 0;
  
  final List<_ContractionRecord> _records = [];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startContraction() {
    HapticFeedback.heavyImpact();
    
    setState(() {
      _isContracting = true;
      _contractionStart = DateTime.now();
      _elapsedSeconds = 0;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _elapsedSeconds++;
      });
    });
  }

  Future<void> _endContraction() async {
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    
    if (_contractionStart == null) return;
    
    final endTime = DateTime.now();
    final duration = endTime.difference(_contractionStart!).inSeconds;
    
    // Calculate interval from last contraction
    int? interval;
    if (_records.isNotEmpty) {
      interval = _contractionStart!.difference(_records.last.startTime).inSeconds;
    }
    
    final record = _ContractionRecord(
      startTime: _contractionStart!,
      endTime: endTime,
      durationSeconds: duration,
      intervalSeconds: interval,
    );
    
    setState(() {
      _records.insert(0, record);
      _isContracting = false;
      _contractionStart = null;
      _elapsedSeconds = 0;
    });
    
    // Save to database
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final pregnancy = appState.activePregnancy;
    
    if (pregnancy != null) {
      await appState.addContractionLog(ContractionLog(
        id: _uuid.v4(),
        pregnancyId: pregnancy.id,
        startTime: record.startTime,
        endTime: record.endTime,
        intensity: _getIntensityLabel(duration),
        createdAt: DateTime.now(),
      ));
    }
  }

  String _getIntensityLabel(int durationSeconds) {
    if (durationSeconds < 30) return 'mild';
    if (durationSeconds < 60) return 'moderate';
    return 'strong';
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
        title: Text('Contraction Timer', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
              AppColors.fireRed.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Alert Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.gold, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Call your provider if contractions are 5 min apart, 1 min long, for 1 hour (5-1-1 rule)',
                          style: AppTheme.bodySmall.copyWith(color: AppColors.gold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Timer Display
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: _isContracting 
                        ? AppColors.fireGradient 
                        : [AppColors.cardDark, AppColors.charcoal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: _isContracting ? [
                    BoxShadow(
                      color: AppColors.fireRed.withValues(alpha: 0.5),
                      blurRadius: 50,
                      spreadRadius: 10,
                    ),
                  ] : null,
                  border: Border.all(
                    color: _isContracting 
                        ? AppColors.fireRed 
                        : AppColors.fireRed.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatTime(_elapsedSeconds),
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isContracting ? 'CONTRACTING' : 'READY',
                      style: AppTheme.titleMedium.copyWith(
                        color: _isContracting ? AppColors.white : AppColors.gray400,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Control Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isContracting 
                            ? AppColors.goldGradient 
                            : AppColors.fireGradient,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (_isContracting ? AppColors.gold : AppColors.fireRed).withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isContracting ? _endContraction : _startContraction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isContracting ? Icons.stop_rounded : Icons.play_arrow_rounded,
                            color: _isContracting ? AppColors.richBlack : AppColors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _isContracting ? 'Contraction Ended' : 'Contraction Started',
                            style: AppTheme.titleMedium.copyWith(
                              color: _isContracting ? AppColors.richBlack : AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Stats Row
              if (_records.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Avg Duration',
                          _formatTime(_calculateAvgDuration()),
                          AppColors.fireRed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Avg Interval',
                          _formatTime(_calculateAvgInterval()),
                          AppColors.royalBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          'Count',
                          '${_records.length}',
                          AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Contraction History
              Expanded(
                child: _buildContractionHistory(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(value, style: AppTheme.titleMedium.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
        ],
      ),
    );
  }

  Widget _buildContractionHistory() {
    if (_records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer_outlined, color: AppColors.gray600, size: 48),
            const SizedBox(height: 16),
            Text('No contractions recorded', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray500)),
            Text('Tap the button when a contraction starts', style: AppTheme.bodySmall.copyWith(color: AppColors.gray600)),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _records.length,
      itemBuilder: (context, index) {
        final record = _records[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.fireRed.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.fireGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '#${_records.length - index}',
                    style: AppTheme.labelMedium.copyWith(color: AppColors.white),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Duration: ${_formatTime(record.durationSeconds)}',
                      style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                    ),
                    if (record.intervalSeconds != null)
                      Text(
                        'Interval: ${_formatTime(record.intervalSeconds!)}',
                        style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                      ),
                  ],
                ),
              ),
              Text(
                _formatTimeOfDay(record.startTime),
                style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimeOfDay(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
  }

  int _calculateAvgDuration() {
    if (_records.isEmpty) return 0;
    final total = _records.fold<int>(0, (sum, r) => sum + r.durationSeconds);
    return total ~/ _records.length;
  }

  int _calculateAvgInterval() {
    final intervals = _records.where((r) => r.intervalSeconds != null).toList();
    if (intervals.isEmpty) return 0;
    final total = intervals.fold<int>(0, (sum, r) => sum + r.intervalSeconds!);
    return total ~/ intervals.length;
  }
}

class _ContractionRecord {
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds;
  final int? intervalSeconds;

  _ContractionRecord({
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    this.intervalSeconds,
  });
}
