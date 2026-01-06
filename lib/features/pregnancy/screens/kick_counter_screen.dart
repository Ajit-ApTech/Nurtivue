import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/pregnancy_models.dart';

class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  final Uuid _uuid = const Uuid();
  KickCountSession? _currentSession;
  bool _isSessionActive = false;
  final List<DateTime> _kickTimes = [];

  void _startSession() {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final pregnancy = appState.activePregnancy;
    
    if (pregnancy == null) return;
    
    setState(() {
      _currentSession = KickCountSession(
        id: _uuid.v4(),
        pregnancyId: pregnancy.id,
        startTime: DateTime.now(),
        kickCount: 0,
        kickTimes: [],
        createdAt: DateTime.now(),
      );
      _isSessionActive = true;
      _kickTimes.clear();
    });
  }

  void _recordKick() {
    if (!_isSessionActive || _currentSession == null) return;
    
    HapticFeedback.mediumImpact();
    
    setState(() {
      _kickTimes.add(DateTime.now());
    });
  }

  Future<void> _endSession() async {
    if (_currentSession == null) return;
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    final updatedSession = _currentSession!.copyWith(
      endTime: DateTime.now(),
      kickCount: _kickTimes.length,
      kickTimes: _kickTimes,
    );
    
    await appState.addKickCountSession(updatedSession);
    
    setState(() {
      _isSessionActive = false;
      _currentSession = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Session saved! ${_kickTimes.length} kicks recorded 🎉'),
          backgroundColor: AppColors.royalBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Kick Counter', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
        backgroundColor: AppColors.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.white),
          onPressed: () {
            if (_isSessionActive) {
              _showExitConfirmation();
            } else {
              Navigator.pop(context);
            }
          },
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
              AppColors.royalBlue.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              
              // Info Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: AppColors.royalBlue, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Count 10 kicks daily. Most babies do this within 2 hours.',
                          style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const Spacer(),
              
              // Kick Counter Display
              Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: AppColors.blueGradient,
                    ).createShader(bounds),
                    child: Text(
                      '${_kickTimes.length}',
                      style: const TextStyle(
                        fontSize: 120,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  Text(
                    _kickTimes.length == 1 ? 'KICK' : 'KICKS',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppColors.royalBlue,
                      letterSpacing: 4,
                    ),
                  ),
                  if (_isSessionActive && _currentSession != null) ...[
                    const SizedBox(height: 16),
                    StreamBuilder(
                      stream: Stream.periodic(const Duration(seconds: 1)),
                      builder: (context, snapshot) {
                        final duration = DateTime.now().difference(_currentSession!.startTime);
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.timer_rounded, color: AppColors.gold, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _formatDuration(duration),
                                style: AppTheme.titleMedium.copyWith(color: AppColors.gold),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
              
              const Spacer(),
              
              // Kick Button
              if (_isSessionActive)
                GestureDetector(
                  onTap: _recordKick,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: AppColors.blueGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.royalBlue.withValues(alpha: 0.5),
                          blurRadius: 40,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.touch_app_rounded, color: AppColors.white, size: 60),
                        const SizedBox(height: 8),
                        Text('TAP', style: AppTheme.titleLarge.copyWith(color: AppColors.white)),
                      ],
                    ),
                  ),
                ),
              
              const SizedBox(height: 40),
              
              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _isSessionActive
                    ? Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: AppColors.goldGradient),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ElevatedButton(
                                onPressed: _endSession,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Text('End Session ✓', style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack)),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Container(
                        width: double.infinity,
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
                          onPressed: _startSession,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: Text('Start Counting 💙', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                        ),
                      ),
              ),
              
              const SizedBox(height: 24),
              
              // Recent Sessions
              if (!_isSessionActive) _buildRecentSessions(),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentSessions() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final sessions = appState.kickCountSessions.take(3).toList();
        
        if (sessions.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recent Sessions', style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
              const SizedBox(height: 12),
              ...sessions.map((session) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${session.kickCount} kicks',
                      style: AppTheme.bodyMedium.copyWith(color: AppColors.royalBlue),
                    ),
                    Text(
                      _formatSessionTime(session.startTime),
                      style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
                    ),
                  ],
                ),
              )),
            ],
          ),
        );
      },
    );
  }

  String _formatSessionTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inMinutes}m ago';
    }
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardDark,
        title: Text('End Session?', style: AppTheme.titleLarge.copyWith(color: AppColors.white)),
        content: Text(
          'You have ${_kickTimes.length} kicks recorded. Do you want to save this session?',
          style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isSessionActive = false;
                _currentSession = null;
                _kickTimes.clear();
              });
              Navigator.pop(context);
            },
            child: Text('Discard', style: TextStyle(color: AppColors.fireRed)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _endSession();
              if (mounted) {
                // Return to previous screen
                if (mounted) Navigator.of(this.context).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.royalBlue),
            child: const Text('Save & Exit'),
          ),
        ],
      ),
    );
  }
}
