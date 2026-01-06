import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/postpartum_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class DiaperLogScreen extends StatefulWidget {
  const DiaperLogScreen({super.key});

  @override
  State<DiaperLogScreen> createState() => _DiaperLogScreenState();
}

class _DiaperLogScreenState extends State<DiaperLogScreen> {
  final Uuid _uuid = const Uuid();
  
  String _selectedType = 'wet';
  String? _selectedStoolColor;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _logDiaper() async {
    HapticFeedback.mediumImpact();
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final postpartum = appState.activePostpartum;
    
    if (postpartum != null) {
      await appState.addDiaperLog(DiaperLog(
        id: _uuid.v4(),
        postpartumId: postpartum.id,
        time: DateTime.now(),
        diaperType: _selectedType,
        stoolColor: _selectedStoolColor,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        createdAt: DateTime.now(),
      ));
    }
    
    _notesController.clear();
    setState(() {
      _selectedType = 'wet';
      _selectedStoolColor = null;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Diaper change logged! 👶'),
          backgroundColor: AppColors.royalBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Diaper Log', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
              // Diaper Type
              Text('Diaper Type', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTypeCard('wet', 'Wet Only', Icons.water_drop_rounded, AppColors.royalBlue)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTypeCard('dirty', 'Dirty Only', Icons.circle, AppColors.gold)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTypeCard('both', 'Both', Icons.change_circle_rounded, AppColors.electricBlue)),
                ],
              ),
              
              // Stool Color (only show for dirty or both)
              if (_selectedType != 'wet') ...[
                const SizedBox(height: 32),
                Text('Stool Color', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildColorChip('Yellow', const Color(0xFFE5BE3C)),
                    _buildColorChip('Mustard', const Color(0xFFC9A839)),
                    _buildColorChip('Green', const Color(0xFF4A7C59)),
                    _buildColorChip('Brown', const Color(0xFF8B4513)),
                    _buildColorChip('Black', const Color(0xFF333333)),
                  ],
                ),
              ],
              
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
                  maxLines: 3,
                  style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                  decoration: InputDecoration(
                    hintText: 'Add any notes...',
                    hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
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
                    onPressed: _logDiaper,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text('Log Diaper Change 👶', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Today's Summary
              _buildTodaySummary(),
              
              const SizedBox(height: 24),
              
              // Recent History
              _buildRecentHistory(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard(String type, String label, IconData icon, Color color) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedType = type;
        if (type == 'wet') _selectedStoolColor = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)]) : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.3)),
          boxShadow: isSelected ? [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ] : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? AppColors.white : color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.labelSmall.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorChip(String label, Color color) {
    final isSelected = _selectedStoolColor == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedStoolColor = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color, width: isSelected ? 2 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white.withValues(alpha: 0.3)),
              ),
            ),
            const SizedBox(width: 8),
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

  Widget _buildTodaySummary() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final today = DateTime.now();
        final todayLogs = appState.diaperLogs.where((log) {
          return log.time.year == today.year &&
                 log.time.month == today.month &&
                 log.time.day == today.day;
        }).toList();
        
        final wetCount = todayLogs.where((l) => l.diaperType == 'wet' || l.diaperType == 'both').length;
        final dirtyCount = todayLogs.where((l) => l.diaperType == 'dirty' || l.diaperType == 'both').length;
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.today_rounded, color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  Text("Today's Summary", style: AppTheme.titleMedium.copyWith(color: AppColors.gold)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem('Wet', wetCount.toString(), Icons.water_drop_rounded, AppColors.royalBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryItem('Dirty', dirtyCount.toString(), Icons.circle, AppColors.gold),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryItem('Total', todayLogs.length.toString(), Icons.change_circle_rounded, AppColors.electricBlue),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: AppTheme.titleLarge.copyWith(color: color)),
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
        ],
      ),
    );
  }

  Widget _buildRecentHistory() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final logs = appState.diaperLogs.take(5).toList();
        
        if (logs.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Changes', style: AppTheme.titleSmall.copyWith(color: AppColors.gray400)),
            const SizedBox(height: 12),
            ...logs.map((log) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _getTypeIcon(log.diaperType),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getTypeLabel(log.diaperType),
                          style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                        ),
                        if (log.stoolColor != null)
                          Text(
                            log.stoolColor!,
                            style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    DateFormat('h:mm a').format(log.time),
                    style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
                  ),
                ],
              ),
            )),
          ],
        );
      },
    );
  }

  Widget _getTypeIcon(String type) {
    switch (type) {
      case 'wet':
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.royalBlue.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.water_drop_rounded, color: AppColors.royalBlue, size: 18),
        );
      case 'dirty':
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.circle, color: AppColors.gold, size: 18),
        );
      default:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.electricBlue.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.change_circle_rounded, color: AppColors.electricBlue, size: 18),
        );
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'wet': return 'Wet Only';
      case 'dirty': return 'Dirty Only';
      default: return 'Wet & Dirty';
    }
  }
}
