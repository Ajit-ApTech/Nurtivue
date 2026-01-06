import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/notification_service.dart';

/// Birth Control Pill Reminder Screen
class PillReminderScreen extends StatefulWidget {
  const PillReminderScreen({super.key});

  @override
  State<PillReminderScreen> createState() => _PillReminderScreenState();
}

class _PillReminderScreenState extends State<PillReminderScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  int _packDay = 1;
  int _packSize = 28; // 21 or 28 day pack
  final List<bool> _pillsTaken = List.filled(28, false);
  
  // Pill type
  String _pillType = 'Combined';
  final List<String> _pillTypes = ['Combined', 'Mini Pill', 'Extended Cycle'];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Pill Reminder', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today's Pill Card
              _buildTodaysPillCard(),
              const SizedBox(height: 24),
              
              // Pill Pack Visualization
              _buildPillPackCard(),
              const SizedBox(height: 24),
              
              // Reminder Settings
              _buildReminderSettings(),
              const SizedBox(height: 24),
              
              // Pill Type Settings
              _buildPillTypeSettings(),
              const SizedBox(height: 24),
              
              // Statistics
              _buildStatistics(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodaysPillCard() {
    final today = DateTime.now();
    final pillTakenToday = _pillsTaken[_packDay - 1];
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: pillTakenToday 
              ? [AppColors.gold.withValues(alpha: 0.2), AppColors.gold.withValues(alpha: 0.1)]
              : [AppColors.royalBlue.withValues(alpha: 0.2), AppColors.royalBlue.withValues(alpha: 0.1)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: pillTakenToday ? AppColors.gold.withValues(alpha: 0.5) : AppColors.royalBlue.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: pillTakenToday ? AppColors.goldGradient : AppColors.blueGradient,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  pillTakenToday ? Icons.check_rounded : Icons.medication_rounded,
                  color: pillTakenToday ? AppColors.richBlack : AppColors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pillTakenToday ? 'Pill Taken! ✓' : 'Today\'s Pill',
                      style: AppTheme.titleMedium.copyWith(
                        color: pillTakenToday ? AppColors.gold : AppColors.white,
                      ),
                    ),
                    Text(
                      'Day $_packDay of $_packSize',
                      style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400),
                    ),
                  ],
                ),
              ),
              Text(
                DateFormat('MMM d').format(today),
                style: AppTheme.titleSmall.copyWith(color: AppColors.gray500),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (!pillTakenToday)
            SizedBox(
              width: double.infinity,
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
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    setState(() {
                      _pillsTaken[_packDay - 1] = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Great job! Pill marked as taken 💊'),
                        backgroundColor: AppColors.gold,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_rounded, color: AppColors.white),
                      const SizedBox(width: 10),
                      Text('Mark as Taken', style: AppTheme.titleSmall.copyWith(color: AppColors.white)),
                    ],
                  ),
                ),
              ),
            ),
          if (pillTakenToday)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.schedule_rounded, color: AppColors.gold, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Taken today at ${_reminderTime.format(context)}',
                    style: AppTheme.bodyMedium.copyWith(color: AppColors.gold),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPillPackCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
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
                  color: AppColors.royalBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.calendar_view_week_rounded, color: AppColors.royalBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Pill Pack', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              const Spacer(),
              TextButton(
                onPressed: () => _showPackSettingsDialog(),
                child: Text('Edit', style: AppTheme.labelMedium.copyWith(color: AppColors.gold)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Week labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              return Text(
                ['S', 'M', 'T', 'W', 'T', 'F', 'S'][index],
                style: AppTheme.labelSmall.copyWith(color: AppColors.gray500),
              );
            }),
          ),
          const SizedBox(height: 12),
          // Pill grid (4 weeks)
          ...List.generate(4, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dayIndex) {
                  final pillIndex = weekIndex * 7 + dayIndex;
                  if (pillIndex >= _packSize) {
                    return const SizedBox(width: 36, height: 36);
                  }
                  
                  final isTaken = _pillsTaken[pillIndex];
                  final isToday = pillIndex == _packDay - 1;
                  final isPlacebo = _packSize == 28 && pillIndex >= 21;
                  
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _pillsTaken[pillIndex] = !_pillsTaken[pillIndex];
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: isTaken 
                            ? LinearGradient(colors: isPlacebo 
                                ? [AppColors.gray500, AppColors.gray600] 
                                : AppColors.goldGradient)
                            : null,
                        color: isTaken ? null : (isPlacebo ? AppColors.gray800 : AppColors.charcoal),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isToday 
                              ? AppColors.royalBlue 
                              : (isTaken ? Colors.transparent : AppColors.gray600),
                          width: isToday ? 2 : 1,
                        ),
                        boxShadow: isToday ? [
                          BoxShadow(
                            color: AppColors.royalBlue.withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ] : null,
                      ),
                      child: Center(
                        child: isTaken
                            ? Icon(Icons.check, color: isPlacebo ? AppColors.gray300 : AppColors.richBlack, size: 18)
                            : Text(
                                '${pillIndex + 1}',
                                style: AppTheme.labelSmall.copyWith(
                                  color: isPlacebo ? AppColors.gray500 : AppColors.gray400,
                                  fontSize: 10,
                                ),
                              ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
          const SizedBox(height: 10),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Active', AppColors.gold),
              const SizedBox(width: 20),
              if (_packSize == 28) _buildLegendItem('Placebo', AppColors.gray500),
              if (_packSize == 28) const SizedBox(width: 20),
              _buildLegendItem('Today', AppColors.royalBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray400)),
      ],
    );
  }

  Widget _buildReminderSettings() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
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
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.alarm_rounded, color: AppColors.gold, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Daily Reminder', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: Text('Enable Reminder', style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
            subtitle: Text(
              _reminderEnabled ? 'Reminder set for ${_reminderTime.format(context)}' : 'You\'ll get a daily reminder to take your pill',
              style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
            ),
            value: _reminderEnabled,
            onChanged: (value) async {
              setState(() => _reminderEnabled = value);
              if (value) {
                await NotificationService().scheduleDailyReminder(
                  id: 1001,
                  title: 'Time to take your pill 💊',
                  body: 'Don\'t forget to take your birth control pill!',
                  hour: _reminderTime.hour,
                  minute: _reminderTime.minute,
                );
              } else {
                await NotificationService().cancelNotification(1001);
              }
            },
            activeThumbColor: AppColors.gold,
            contentPadding: EdgeInsets.zero,
          ),
          if (_reminderEnabled) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _reminderTime,
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: AppColors.gold,
                          surface: AppColors.cardDark,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (picked != null) {
                  setState(() => _reminderTime = picked);
                  // Update notification
                  await NotificationService().scheduleDailyReminder(
                    id: 1001,
                    title: 'Time to take your pill 💊',
                    body: 'Don\'t forget to take your birth control pill!',
                    hour: picked.hour,
                    minute: picked.minute,
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.charcoal,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time_rounded, color: AppColors.gold),
                    const SizedBox(width: 12),
                    Text(
                      _reminderTime.format(context),
                      style: AppTheme.titleMedium.copyWith(color: AppColors.white),
                    ),
                    const Spacer(),
                    Text('Change', style: AppTheme.labelMedium.copyWith(color: AppColors.gold)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPillTypeSettings() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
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
                  color: AppColors.electricBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.medication_liquid_rounded, color: AppColors.electricBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Pill Type', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _pillTypes.map((type) {
              final isSelected = _pillType == type;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _pillType = type);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected 
                        ? const LinearGradient(colors: AppColors.blueGradient)
                        : null,
                    color: isSelected ? null : AppColors.charcoal,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.electricBlue : AppColors.gray600,
                    ),
                  ),
                  child: Text(
                    type,
                    style: AppTheme.labelMedium.copyWith(
                      color: isSelected ? AppColors.white : AppColors.gray400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.electricBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.electricBlue, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _getPillTypeDescription(),
                    style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getPillTypeDescription() {
    switch (_pillType) {
      case 'Combined':
        return 'Contains estrogen and progestin. Take 21 active pills + 7 placebo pills.';
      case 'Mini Pill':
        return 'Progestin-only pill. Take at the same time every day, all 28 pills are active.';
      case 'Extended Cycle':
        return 'Skip placebo week for fewer periods. Usually 84 active + 7 inactive days.';
      default:
        return '';
    }
  }

  Widget _buildStatistics() {
    final pillsTakenCount = _pillsTaken.where((t) => t).length;
    final adherenceRate = _packDay > 0 ? (pillsTakenCount / _packDay * 100).round() : 0;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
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
                  color: AppColors.flameOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.insights_rounded, color: AppColors.flameOrange, size: 20),
              ),
              const SizedBox(width: 12),
              Text('This Pack', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Pills Taken',
                  '$pillsTakenCount / $_packSize',
                  Icons.medication_rounded,
                  AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Adherence',
                  '$adherenceRate%',
                  Icons.track_changes_rounded,
                  adherenceRate >= 90 ? AppColors.gold : (adherenceRate >= 70 ? AppColors.flameOrange : AppColors.fireRed),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  'Missed',
                  '${_packDay - pillsTakenCount}',
                  Icons.cancel_outlined,
                  AppColors.fireRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value, style: AppTheme.titleMedium.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.labelSmall.copyWith(color: AppColors.gray500, fontSize: 10)),
        ],
      ),
    );
  }

  void _showPackSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.gray600,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Pack Settings', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                  const SizedBox(height: 20),
                  Text('Pack Size', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(() => _packSize = 21),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: _packSize == 21 
                                  ? const LinearGradient(colors: AppColors.goldGradient)
                                  : null,
                              color: _packSize == 21 ? null : AppColors.charcoal,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _packSize == 21 ? AppColors.gold : AppColors.gray600),
                            ),
                            child: Center(
                              child: Text(
                                '21 Days',
                                style: AppTheme.titleSmall.copyWith(
                                  color: _packSize == 21 ? AppColors.richBlack : AppColors.gray400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(() => _packSize = 28),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: _packSize == 28 
                                  ? const LinearGradient(colors: AppColors.goldGradient)
                                  : null,
                              color: _packSize == 28 ? null : AppColors.charcoal,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _packSize == 28 ? AppColors.gold : AppColors.gray600),
                            ),
                            child: Center(
                              child: Text(
                                '28 Days',
                                style: AppTheme.titleSmall.copyWith(
                                  color: _packSize == 28 ? AppColors.richBlack : AppColors.gray400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Current Day in Pack', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (_packDay > 1) {
                            setModalState(() => _packDay--);
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.remove, color: AppColors.gold),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Text(
                        'Day $_packDay',
                        style: AppTheme.displaySmall.copyWith(color: AppColors.gold),
                      ),
                      const SizedBox(width: 20),
                      IconButton(
                        onPressed: () {
                          if (_packDay < _packSize) {
                            setModalState(() => _packDay++);
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.add, color: AppColors.gold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.goldGradient),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text('Save Settings', style: AppTheme.titleSmall.copyWith(color: AppColors.richBlack)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
