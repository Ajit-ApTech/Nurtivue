import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/additional_models.dart';

class MoodCheckScreen extends StatefulWidget {
  const MoodCheckScreen({super.key});

  @override
  State<MoodCheckScreen> createState() => _MoodCheckScreenState();
}

class _MoodCheckScreenState extends State<MoodCheckScreen> {
  final Uuid _uuid = const Uuid();
  
  String? _selectedMood;
  int _energyLevel = 5;
  int _anxietyLevel = 3;
  final TextEditingController _notesController = TextEditingController();

  final List<_MoodOption> _moodOptions = [
    _MoodOption('Great', '😍', AppColors.gold),
    _MoodOption('Good', '😊', AppColors.electricBlue),
    _MoodOption('Okay', '😐', AppColors.flameOrange),
    _MoodOption('Tired', '😴', AppColors.royalBlue),
    _MoodOption('Sad', '😢', AppColors.deepBlue),
    _MoodOption('Anxious', '😰', AppColors.sunsetOrange),
    _MoodOption('Overwhelmed', '😫', AppColors.fireRed),
    _MoodOption('Irritable', '😤', AppColors.crimson),
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMood() async {
    if (_selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select how you\'re feeling'),
          backgroundColor: AppColors.fireRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    
    HapticFeedback.mediumImpact();
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    await appState.addMoodLog(MoodLog(
      id: _uuid.v4(),
      date: DateTime.now(),
      mood: _selectedMood!,
      energyLevel: _energyLevel,
      anxietyLevel: _anxietyLevel,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      createdAt: DateTime.now(),
    ));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mood logged! Take care of yourself 💛'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Mental Health Check', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
              AppColors.royalBlue.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Intro Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.royalBlue.withValues(alpha: 0.2), AppColors.royalBlue.withValues(alpha: 0.1)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.blueGradient),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.favorite_rounded, color: AppColors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('How are you feeling?', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                          const SizedBox(height: 4),
                          Text('Your mental health matters 💛', style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Mood Selection
              Text('Select Your Mood', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 16),
              
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _moodOptions.map((mood) => _buildMoodButton(mood)).toList(),
              ),
              
              const SizedBox(height: 32),
              
              // Energy Level
              Text('Energy Level', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 8),
              Text('How energetic do you feel?', style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
              const SizedBox(height: 16),
              _buildSlider(
                value: _energyLevel,
                min: 1,
                max: 10,
                color: AppColors.gold,
                leftLabel: '🔋 Low',
                rightLabel: 'High ⚡',
                onChanged: (val) => setState(() => _energyLevel = val.round()),
              ),
              
              const SizedBox(height: 32),
              
              // Anxiety Level
              Text('Anxiety Level', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 8),
              Text('Rate your anxiety/stress', style: AppTheme.bodySmall.copyWith(color: AppColors.gray400)),
              const SizedBox(height: 16),
              _buildSlider(
                value: _anxietyLevel,
                min: 1,
                max: 10,
                color: AppColors.royalBlue,
                leftLabel: '😌 Calm',
                rightLabel: 'Stressed 😰',
                onChanged: (val) => setState(() => _anxietyLevel = val.round()),
              ),
              
              const SizedBox(height: 32),
              
              // Notes
              Text('Notes (Optional)', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gray600.withValues(alpha: 0.3)),
                ),
                child: TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                  decoration: InputDecoration(
                    hintText: 'Write about how you\'re feeling...',
                    hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              
              // Warning for concerning moods
              if (_selectedMood == 'Overwhelmed' || _selectedMood == 'Anxious' || _anxietyLevel >= 8) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.support_rounded, color: AppColors.gold, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('You\'re not alone', style: AppTheme.titleSmall.copyWith(color: AppColors.gold)),
                            const SizedBox(height: 4),
                            Text(
                              'If you\'re struggling, please reach out to your healthcare provider or a mental health professional.',
                              style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 32),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.goldGradient),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _saveMood,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text('Save Check-in 💛', style: AppTheme.titleMedium.copyWith(color: AppColors.richBlack)),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Recent Moods
              _buildRecentMoods(),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodButton(_MoodOption mood) {
    final isSelected = _selectedMood == mood.label;
    return GestureDetector(
      onTap: () => setState(() => _selectedMood = mood.label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(colors: [mood.color, mood.color.withValues(alpha: 0.8)]) : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? mood.color : mood.color.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: mood.color.withValues(alpha: 0.3),
              blurRadius: 10,
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mood.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              mood.label,
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider({
    required int value,
    required int min,
    required int max,
    required Color color,
    required String leftLabel,
    required String rightLabel,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(leftLabel, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$value', style: AppTheme.titleMedium.copyWith(color: color)),
            ),
            Text(rightLabel, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color,
            inactiveTrackColor: color.withValues(alpha: 0.2),
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.2),
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
          ),
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentMoods() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final moods = appState.moodLogs.take(5).toList();
        
        if (moods.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Check-ins', style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
            const SizedBox(height: 12),
            ...moods.map((mood) {
              final moodOption = _moodOptions.firstWhere(
                (m) => m.label == mood.mood,
                orElse: () => _MoodOption(mood.mood, '😊', AppColors.gray500),
              );
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: moodOption.color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Text(moodOption.emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(mood.mood, style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
                          Text(
                            'Energy: ${mood.energyLevel}/10 • Anxiety: ${mood.anxietyLevel}/10',
                            style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      DateFormat('MMM d').format(mood.date),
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

class _MoodOption {
  final String label;
  final String emoji;
  final Color color;

  _MoodOption(this.label, this.emoji, this.color);
}
