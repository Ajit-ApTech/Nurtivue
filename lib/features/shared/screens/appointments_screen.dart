import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/additional_models.dart';
import '../../../data/services/notification_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final Uuid _uuid = const Uuid();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addAppointment() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title'), backgroundColor: AppColors.fireRed),
      );
      return;
    }
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    final appointmentDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    
    final appointmentId = _uuid.v4();
    await appState.addAppointment(Appointment(
      id: appointmentId,
      title: _titleController.text,
      dateTime: appointmentDateTime,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      type: _getModeType(appState),
      reminderMinutes: 60,
      createdAt: DateTime.now(),
    ));

    // Schedule Notification (1 hour before)
    if (appointmentDateTime.isAfter(DateTime.now())) {
      final reminderTime = appointmentDateTime.subtract(const Duration(minutes: 60));
      if (reminderTime.isAfter(DateTime.now())) {
        await NotificationService().scheduleNotification(
          id: appointmentId.hashCode,
          title: 'Upcoming Appointment: ${_titleController.text}',
          body: 'You have a ${_getModeType(appState)} appointment at ${DateFormat('h:mm a').format(appointmentDateTime)}.',
          scheduledDate: reminderTime,
        );
      } else {
        // If appointment is within 1 hour, schedule for now or just skip
        await NotificationService().scheduleNotification(
          id: appointmentId.hashCode,
          title: 'Appointment Starting Soon: ${_titleController.text}',
          body: 'Your appointment is at ${DateFormat('h:mm a').format(appointmentDateTime)}.',
          scheduledDate: DateTime.now().add(const Duration(seconds: 10)),
        );
      }
    }
    
    final savedTitle = _titleController.text;
    _titleController.clear();
    _notesController.clear();
    if (!mounted) return;
    
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment "$savedTitle" scheduled! 🗓️'),
        backgroundColor: AppColors.royalBlue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _getModeType(AppStateProvider appState) {
    switch (appState.currentMode) {
      case UserMode.period: return 'Period';
      case UserMode.pregnancy: return 'Pregnancy';
      case UserMode.postpartum: return 'Postpartum';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Health Appointments', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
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
        child: Column(
          children: [
            Expanded(
              child: _buildAppointmentsList(),
            ),
            _buildFAB(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsList() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final appointments = appState.appointments;
        
        if (appointments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_month_rounded, color: AppColors.gray600, size: 64),
                const SizedBox(height: 16),
                Text('No appointments scheduled', style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
                Text('Tap the + button to add one', style: AppTheme.bodySmall.copyWith(color: AppColors.gray600)),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final apt = appointments[index];
            final isUpcoming = apt.dateTime.isAfter(DateTime.now());
            
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isUpcoming ? AppColors.royalBlue.withValues(alpha: 0.3) : AppColors.gray600.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (isUpcoming ? AppColors.royalBlue : AppColors.gray600).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormat('MMM').format(apt.dateTime).toUpperCase(),
                          style: AppTheme.labelSmall.copyWith(color: isUpcoming ? AppColors.royalBlue : AppColors.gray400, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          DateFormat('d').format(apt.dateTime),
                          style: AppTheme.titleLarge.copyWith(color: isUpcoming ? AppColors.white : AppColors.gray400),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(apt.title, style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded, color: AppColors.gray500, size: 14),
                            const SizedBox(width: 4),
                            Text(DateFormat('h:mm a').format(apt.dateTime), style: AppTheme.bodySmall.copyWith(color: AppColors.gray500)),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(apt.type, style: AppTheme.labelSmall.copyWith(color: AppColors.gold, fontSize: 10)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isUpcoming)
                    Icon(Icons.more_vert_rounded, color: AppColors.gray600),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFAB() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: AppColors.blueGradient),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: AppColors.royalBlue.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 6)),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => _showAddAppointmentSheet(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: AppColors.white),
                const SizedBox(width: 8),
                Text('Add Appointment', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddAppointmentSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Schedule Appointment', style: AppTheme.headlineSmall.copyWith(color: AppColors.white)),
              const SizedBox(height: 24),
              TextField(
                controller: _titleController,
                style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: 'Appointment Title (e.g. Ultrasound)',
                  hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
                  filled: true,
                  fillColor: AppColors.charcoal,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) setSheetState(() => _selectedDate = date);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.charcoal, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, color: AppColors.royalBlue, size: 18),
                            const SizedBox(width: 12),
                            Text(DateFormat('MMM d, yyyy').format(_selectedDate), style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (time != null) setSheetState(() => _selectedTime = time);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.charcoal, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.access_time_rounded, color: AppColors.royalBlue, size: 18),
                          const SizedBox(width: 12),
                          Text(_selectedTime.format(context), style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _notesController,
                maxLines: 2,
                style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: 'Notes (Optional)',
                  hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
                  filled: true,
                  fillColor: AppColors.charcoal,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _addAppointment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.royalBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Schedule'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
