import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/period_models.dart';

class SymptomLogScreen extends StatefulWidget {
  final DateTime date;
  const SymptomLogScreen({super.key, required this.date});

  @override
  State<SymptomLogScreen> createState() => _SymptomLogScreenState();
}

class _SymptomLogScreenState extends State<SymptomLogScreen> {
  final List<String> _selectedSymptoms = [];
  String? _selectedMood;
  String? _selectedFlow;
  final TextEditingController _notesController = TextEditingController();

  final Map<String, List<String>> _symptomCategories = {
    'Common': ['Cramps', 'Headache', 'Bloating', 'Acne', 'Fatigue'],
    'Physical': ['Backache', 'Breast Tenderness', 'Nausea', 'Aching Muscles'],
    'Mood': ['Anxious', 'Irritable', 'Mood Swings', 'Depressed', 'Happy'],
    'Other': ['Insomnia', 'Cravings', 'Dizziness', 'Constipation'],
  };

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleSymptom(String symptom) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedSymptoms.contains(symptom)) {
        _selectedSymptoms.remove(symptom);
      } else {
        _selectedSymptoms.add(symptom);
      }
    });
  }

  Future<void> _saveLog() async {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    final dailyLog = DailyLog(
      id: const Uuid().v4(),
      date: widget.date,
      symptoms: _selectedSymptoms,
      mood: _selectedMood,
      flow: _selectedFlow != null ? _parseFlow(_selectedFlow!) : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    await appState.addDailyLog(dailyLog);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Daily log saved for ${DateFormat('MMM d').format(widget.date)}!'),
          backgroundColor: AppColors.fireRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  FlowIntensity? _parseFlow(String label) {
    if (label == 'None') return null;
    return FlowIntensity.values.firstWhere(
      (e) => e.name.toLowerCase() == label.toLowerCase(),
      orElse: () => FlowIntensity.medium,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Daily Log', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
        backgroundColor: AppColors.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saveLog,
            child: Text('SAVE', style: AppTheme.titleMedium.copyWith(color: AppColors.fireRed)),
          ),
          const SizedBox(width: 8),
        ],
      ),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, MMMM d').format(widget.date),
                style: AppTheme.headlineSmall.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 32),
              
              // Flow Intensity
              Text('Flow Intensity', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 16),
              _buildFlowSelector(),
              
              const SizedBox(height: 32),
              
              // Symptoms
              ..._symptomCategories.entries.map((entry) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    children: entry.value.map((symptom) => _buildSymptomChip(symptom)).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
              )),
              
              // Notes
              Text('Notes', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.fireRed.withValues(alpha: 0.2)),
                ),
                child: TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                  decoration: InputDecoration(
                    hintText: 'Add notes about how you feel...',
                    hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlowSelector() {
    final flows = ['None', 'Spotting', 'Light', 'Medium', 'Heavy'];
    return Row(
      children: flows.map((f) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _selectedFlow = f),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: _selectedFlow == f ? AppColors.fireRed : AppColors.cardDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedFlow == f ? AppColors.fireRed : AppColors.gray600,
              ),
            ),
            child: Text(
              f,
              textAlign: TextAlign.center,
              style: AppTheme.labelSmall.copyWith(
                color: _selectedFlow == f ? AppColors.white : AppColors.gray400,
              ),
            ),
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildSymptomChip(String symptom) {
    final isSelected = _selectedSymptoms.contains(symptom);
    return GestureDetector(
      onTap: () => _toggleSymptom(symptom),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.fireRed.withValues(alpha: 0.2) : AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.fireRed : AppColors.gray600.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.fireRed.withValues(alpha: 0.2),
              blurRadius: 8,
            ),
          ] : null,
        ),
        child: Text(
          symptom,
          style: AppTheme.bodySmall.copyWith(
            color: isSelected ? AppColors.fireRed : AppColors.gray400,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
