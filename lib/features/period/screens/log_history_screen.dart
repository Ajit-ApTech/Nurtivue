import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import 'daily_log_screen.dart';

/// Log History Screen - Displays all logs organized by date
class LogHistoryScreen extends StatefulWidget {
  const LogHistoryScreen({super.key});

  @override
  State<LogHistoryScreen> createState() => _LogHistoryScreenState();
}

class _LogHistoryScreenState extends State<LogHistoryScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Period', 'Symptoms', 'Mood', 'Flow'];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          backgroundColor: AppColors.richBlack,
          appBar: AppBar(
            title: Text('Log History', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
            backgroundColor: AppColors.richBlack,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: AppColors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.add_rounded, color: AppColors.gold),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const DailyLogScreen()),
                  );
                },
              ),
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
            child: Column(
              children: [
                // Filter Chips
                _buildFilterChips(),
                
                // Log List
                Expanded(
                  child: _buildLogList(appState),
                ),
              ],
            ),
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.goldGradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DailyLogScreen()),
                );
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              icon: Icon(Icons.add_rounded, color: AppColors.richBlack),
              label: Text('Log Today', style: AppTheme.labelMedium.copyWith(color: AppColors.richBlack)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedFilter = filter);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected 
                    ? const LinearGradient(colors: AppColors.fireGradient)
                    : null,
                color: isSelected ? null : AppColors.cardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.fireRed : AppColors.fireRed.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  filter,
                  style: AppTheme.labelMedium.copyWith(
                    color: isSelected ? AppColors.white : AppColors.gray400,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogList(AppStateProvider appState) {
    // Combine and sort all logs by date
    final List<_LogEntry> allLogs = [];
    
    // Add period logs
    for (final log in appState.periodLogs) {
      allLogs.add(_LogEntry(
        date: log.periodStartDate,
        type: 'Period',
        title: 'Period Started',
        subtitle: 'Flow: ${log.flowIntensity.name}',
        icon: Icons.water_drop_rounded,
        color: AppColors.fireRed,
        data: log,
      ));
      
      if (log.periodEndDate != null) {
        allLogs.add(_LogEntry(
          date: log.periodEndDate!,
          type: 'Period',
          title: 'Period Ended',
          subtitle: '${log.periodDuration} days',
          icon: Icons.check_circle_rounded,
          color: AppColors.gold,
          data: log,
        ));
      }
    }
    
    // Add daily logs
    for (final log in appState.dailyLogs) {
      final details = <String>[];
      if (log.mood != null) details.add('Mood: ${log.mood}');
      if (log.symptoms.isNotEmpty) details.add('${log.symptoms.length} symptoms');
      if (log.flow != null) details.add('Flow: ${log.flow!.name}');
      
      if (details.isNotEmpty) {
        allLogs.add(_LogEntry(
          date: log.date,
          type: log.flow != null ? 'Flow' : (log.mood != null ? 'Mood' : 'Symptoms'),
          title: 'Daily Log',
          subtitle: details.join(' • '),
          icon: Icons.edit_note_rounded,
          color: AppColors.electricBlue,
          data: log,
        ));
      }
    }
    
    // Filter logs
    List<_LogEntry> filteredLogs = allLogs;
    if (_selectedFilter != 'All') {
      filteredLogs = allLogs.where((log) => log.type == _selectedFilter).toList();
    }
    
    // Sort by date (newest first)
    filteredLogs.sort((a, b) => b.date.compareTo(a.date));
    
    // Group by date
    final Map<String, List<_LogEntry>> groupedLogs = {};
    for (final log in filteredLogs) {
      final dateKey = DateFormat('yyyy-MM-dd').format(log.date);
      groupedLogs.putIfAbsent(dateKey, () => []).add(log);
    }
    
    if (groupedLogs.isEmpty) {
      return _buildEmptyState();
    }
    
    final sortedDates = groupedLogs.keys.toList()..sort((a, b) => b.compareTo(a));
    
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      itemCount: sortedDates.length,
      itemBuilder: (context, index) {
        final dateKey = sortedDates[index];
        final logs = groupedLogs[dateKey]!;
        final date = DateTime.parse(dateKey);
        
        return _buildDateGroup(date, logs);
      },
    );
  }

  Widget _buildDateGroup(DateTime date, List<_LogEntry> logs) {
    final isToday = _isSameDay(date, DateTime.now());
    final isYesterday = _isSameDay(date, DateTime.now().subtract(const Duration(days: 1)));
    
    String dateLabel;
    if (isToday) {
      dateLabel = 'Today';
    } else if (isYesterday) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = DateFormat('EEEE, MMM d').format(date);
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                ),
                child: Text(
                  dateLabel,
                  style: AppTheme.titleSmall.copyWith(color: AppColors.gold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.gray700,
                ),
              ),
            ],
          ),
        ),
        ...logs.map((log) => _buildLogCard(log, date)),
      ],
    );
  }

  Widget _buildLogCard(_LogEntry log, DateTime date) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DailyLogScreen(selectedDate: date),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: log.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [log.color, log.color.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(log.icon, color: AppColors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(log.title, style: AppTheme.titleSmall.copyWith(color: AppColors.white)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: log.color.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          log.type,
                          style: AppTheme.labelSmall.copyWith(color: log.color, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    log.subtitle,
                    style: AppTheme.bodySmall.copyWith(color: AppColors.gray400),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.gray600),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_rounded, color: AppColors.gray500, size: 48),
          ),
          const SizedBox(height: 20),
          Text('No logs yet', style: AppTheme.titleMedium.copyWith(color: AppColors.gray400)),
          const SizedBox(height: 8),
          Text(
            'Start tracking to see your history here',
            style: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.goldGradient),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DailyLogScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              icon: Icon(Icons.add_rounded, color: AppColors.richBlack),
              label: Text('Add First Log', style: AppTheme.titleSmall.copyWith(color: AppColors.richBlack)),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _LogEntry {
  final DateTime date;
  final String type;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final dynamic data;

  _LogEntry({
    required this.date,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.data,
  });
}
