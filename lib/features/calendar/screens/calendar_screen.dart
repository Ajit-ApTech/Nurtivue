import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../period/screens/symptom_log_screen.dart';
import '../../shared/screens/mood_check_screen.dart';
import '../../shared/screens/appointments_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final activeColor = _getActiveColor(appState.currentMode);
        
        return Scaffold(
          backgroundColor: AppColors.richBlack,
          appBar: AppBar(
            title: Text('Calendar', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
            backgroundColor: AppColors.richBlack,
            elevation: 0,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [activeColor, activeColor.withValues(alpha: 0.7)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: AppColors.white),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('MMM yyyy').format(_focusedDay),
                      style: AppTheme.labelMedium.copyWith(color: AppColors.white),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.assignment_ind_rounded, color: AppColors.white),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AppointmentsScreen()),
                ),
                tooltip: 'Appointments',
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: activeColor.withValues(alpha: 0.2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                    _showDayDetails(context, selectedDay, appState);
                  },
                  onFormatChanged: (format) {
                    setState(() { _calendarFormat = format; });
                  },
                  onPageChanged: (focusedDay) {
                    _focusedDay = focusedDay;
                  },
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: const TextStyle(color: AppColors.white),
                    weekendTextStyle: TextStyle(color: activeColor.withValues(alpha: 0.8)),
                    outsideTextStyle: TextStyle(color: AppColors.gray600),
                    todayDecoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [activeColor.withValues(alpha: 0.5), activeColor.withValues(alpha: 0.3)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
                    selectedDecoration: BoxDecoration(
                      gradient: LinearGradient(colors: [activeColor, activeColor.withValues(alpha: 0.8)]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    selectedTextStyle: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold),
                    markerDecoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: true,
                    titleCentered: true,
                    titleTextStyle: AppTheme.titleMedium.copyWith(color: AppColors.white),
                    leftChevronIcon: Icon(Icons.chevron_left, color: activeColor),
                    rightChevronIcon: Icon(Icons.chevron_right, color: activeColor),
                    formatButtonDecoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [activeColor.withValues(alpha: 0.3), activeColor.withValues(alpha: 0.1)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: activeColor.withValues(alpha: 0.5)),
                    ),
                    formatButtonTextStyle: TextStyle(color: activeColor),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
                    weekendStyle: TextStyle(color: activeColor, fontWeight: FontWeight.w600),
                  ),
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, date, events) {
                      return _buildDayMarker(date, appState, activeColor);
                    },
                  ),
                ),
              ),
              Expanded(
                child: _buildSelectedDayInfo(appState, activeColor),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget? _buildDayMarker(DateTime date, AppStateProvider appState, Color activeColor) {
    final periodLogs = appState.periodLogs;
    
    for (final log in periodLogs) {
      final start = DateTime(log.periodStartDate.year, log.periodStartDate.month, log.periodStartDate.day);
      final end = log.periodEndDate != null 
          ? DateTime(log.periodEndDate!.year, log.periodEndDate!.month, log.periodEndDate!.day)
          : start.add(Duration(days: appState.userProfile?.defaultPeriodLength ?? 5));
      final current = DateTime(date.year, date.month, date.day);
      
      if (current.isAfter(start.subtract(const Duration(days: 1))) && 
          current.isBefore(end.add(const Duration(days: 1)))) {
        return Positioned(
          bottom: 1,
          child: Container(
            width: 8, height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.fireRed, AppColors.flameOrange]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.fireRed.withValues(alpha: 0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        );
      }
    }
    return null;
  }

  Widget _buildSelectedDayInfo(AppStateProvider appState, Color activeColor) {
    if (_selectedDay == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app_rounded, size: 50, color: AppColors.gray600),
            const SizedBox(height: 12),
            Text('Select a day to view details', 
                style: AppTheme.bodyMedium.copyWith(color: AppColors.gray500)),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: activeColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [activeColor, activeColor.withValues(alpha: 0.7)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.event, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(DateFormat('EEEE, MMMM d').format(_selectedDay!), 
                  style: AppTheme.titleLarge.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Text('No logs for this day', 
              style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [activeColor, activeColor.withValues(alpha: 0.8)]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  final date = _selectedDay ?? DateTime.now();
                  Widget screen;
                  if (appState.currentMode == UserMode.period) {
                    screen = SymptomLogScreen(date: date);
                  } else {
                    screen = const MoodCheckScreen();
                  }
                  Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
                },
                icon: const Icon(Icons.add_rounded, color: AppColors.white),
                label: Text('Add Log', style: TextStyle(color: AppColors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDayDetails(BuildContext context, DateTime day, AppStateProvider appState) {}

  Color _getActiveColor(UserMode mode) {
    switch (mode) {
      case UserMode.pregnancy: return AppColors.royalBlue;
      case UserMode.postpartum: return AppColors.gold;
      default: return AppColors.fireRed;
    }
  }
}
