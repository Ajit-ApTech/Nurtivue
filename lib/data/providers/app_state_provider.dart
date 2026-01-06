import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/period_models.dart';
import '../models/pregnancy_models.dart';
import '../models/postpartum_models.dart';
import '../models/additional_models.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';
import '../../core/constants/app_constants.dart';

/// Main App State Provider
/// Manages all application state and data persistence
class AppStateProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final StorageService _storage = StorageService();
  final Uuid _uuid = const Uuid();

  // ============ Loading State ============
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // ============ User Profile ============
  UserProfile? _userProfile;
  UserProfile? get userProfile => _userProfile;

  // ============ Current Mode ============
  UserMode _currentMode = UserMode.period;
  UserMode get currentMode => _currentMode;

  // ============ Period Tracking ============
  List<PeriodLog> _periodLogs = [];
  List<PeriodLog> get periodLogs => _periodLogs;

  PeriodLog? get lastPeriodLog {
    if (_periodLogs.isEmpty) return null;
    return _periodLogs.first;
  }

  bool get isOnPeriod {
    if (_periodLogs.isEmpty) return false;
    final last = _periodLogs.first;
    return last.isOngoing;
  }

  int get currentCycleDay {
    if (_periodLogs.isEmpty) return 1;
    final lastStart = _periodLogs.first.periodStartDate;
    return DateTime.now().difference(lastStart).inDays + 1;
  }

  double get averageCycleLength {
    if (_periodLogs.length < 2) {
      return _userProfile?.defaultCycleLength.toDouble() ?? 28.0;
    }

    int totalDays = 0;
    int cycleCount = 0;

    for (int i = 0; i < _periodLogs.length - 1 && i < 6; i++) {
      final current = _periodLogs[i].periodStartDate;
      final previous = _periodLogs[i + 1].periodStartDate;
      final cycleDays = current.difference(previous).inDays;
      
      if (cycleDays >= AppConstants.minCycleLength && 
          cycleDays <= AppConstants.maxCycleLength) {
        totalDays += cycleDays;
        cycleCount++;
      }
    }

    return cycleCount > 0 ? totalDays / cycleCount : 28.0;
  }

  PeriodPrediction? get nextPeriodPrediction {
    if (_periodLogs.isEmpty) return null;

    final avgCycle = averageCycleLength.round();
    final lastStart = _periodLogs.first.periodStartDate;
    final expectedStart = lastStart.add(Duration(days: avgCycle));

    // Calculate confidence
    ConfidenceLevel confidence = ConfidenceLevel.low;
    if (_periodLogs.length >= 6) {
      confidence = ConfidenceLevel.high;
    } else if (_periodLogs.length >= 3) {
      confidence = ConfidenceLevel.medium;
    }

    // Fertile window calculation (roughly days 10-16 of next cycle)
    final fertileStart = expectedStart.subtract(Duration(days: avgCycle - 10));
    final fertileEnd = expectedStart.subtract(Duration(days: avgCycle - 16));
    final ovulation = expectedStart.subtract(Duration(days: avgCycle - 14));

    return PeriodPrediction(
      expectedStartDate: expectedStart,
      expectedEndDate: expectedStart.add(Duration(
          days: _userProfile?.defaultPeriodLength ?? 5)),
      uncertaintyDays: confidence == ConfidenceLevel.high ? 1 : 2,
      confidenceLevel: confidence,
      basedOnCycleCount: _periodLogs.length,
      averageCycleLength: avgCycle.toDouble(),
      fertileWindowStart: fertileStart,
      fertileWindowEnd: fertileEnd,
      estimatedOvulationDate: ovulation,
    );
  }

  // ============ Pregnancy ============
  Pregnancy? _activePregnancy;
  Pregnancy? get activePregnancy => _activePregnancy;

  List<KickCountSession> _kickCountSessions = [];
  List<KickCountSession> get kickCountSessions => _kickCountSessions;

  List<ContractionLog> _contractionLogs = [];
  List<ContractionLog> get contractionLogs => _contractionLogs;

  // ============ Postpartum ============
  PostpartumRecord? _activePostpartum;
  PostpartumRecord? get activePostpartum => _activePostpartum;

  List<FeedingLog> _feedingLogs = [];
  List<FeedingLog> get feedingLogs => _feedingLogs;

  List<DiaperLog> _diaperLogs = [];
  List<DiaperLog> get diaperLogs => _diaperLogs;

  List<BabySleepLog> _babySleepLogs = [];
  List<BabySleepLog> get babySleepLogs => _babySleepLogs;

  // ============ Weight Tracking ============
  List<WeightLog> _weightLogs = [];
  List<WeightLog> get weightLogs => _weightLogs;

  // ============ Daily Logs (Symptom Tracking) ============
  List<DailyLog> _dailyLogs = [];
  List<DailyLog> get dailyLogs => _dailyLogs;

  // ============ Appointments ============
  List<Appointment> _appointments = [];
  List<Appointment> get appointments => _appointments;

  // ============ Mood Tracking ============
  List<MoodLog> _moodLogs = [];
  List<MoodLog> get moodLogs => _moodLogs;

  // ============ Initialize ============
  
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Record app open
      await _storage.recordAppOpen();
      
      // Load user profile
      await _loadUserProfile();
      
      // Load current mode
      final modeString = await _storage.getCurrentMode();
      _currentMode = UserMode.values.firstWhere(
        (m) => m.name == modeString,
        orElse: () => UserMode.period,
      );

      // Load data based on mode
      await _loadPeriodData();
      await _loadPregnancyData();
      await _loadPostpartumData();
      await _loadMoodLogs();
      await _loadAppointments();

    } catch (e) {
      debugPrint('Error initializing app state: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadUserProfile() async {
    final profileData = await _db.getUserProfile();
    
    if (profileData != null) {
      _userProfile = UserProfile(
        id: profileData['id'].toString(),
        name: profileData['name'],
        dateOfBirth: profileData['date_of_birth'] != null 
            ? DateTime.parse(profileData['date_of_birth']) 
            : null,
        currentMode: UserMode.values.firstWhere(
          (m) => m.name == profileData['current_mode'],
          orElse: () => UserMode.period,
        ),
        defaultCycleLength: profileData['default_cycle_length'] ?? 28,
        defaultPeriodLength: profileData['default_period_length'] ?? 5,
        notificationsEnabled: profileData['notifications_enabled'] == 1,
        onboardingCompleted: profileData['onboarding_completed'] == 1,
      );
    } else {
      // Check storage for onboarding status
      final onboardingDone = await _storage.isOnboardingCompleted();
      final cycleLength = await _storage.getDefaultCycleLength();
      final periodLength = await _storage.getDefaultPeriodLength();
      
      _userProfile = UserProfile(
        id: _uuid.v4(),
        defaultCycleLength: cycleLength,
        defaultPeriodLength: periodLength,
        onboardingCompleted: onboardingDone,
      );
    }
  }

  Future<void> _loadPeriodData() async {
    final logsData = await _db.getPeriodLogs();
    
    _periodLogs = logsData.map((data) => PeriodLog(
      id: data['id'],
      periodStartDate: DateTime.parse(data['period_start_date']),
      periodEndDate: data['period_end_date'] != null 
          ? DateTime.parse(data['period_end_date']) 
          : null,
      flowIntensity: FlowIntensity.values.firstWhere(
        (f) => f.name == data['flow_intensity'],
        orElse: () => FlowIntensity.medium,
      ),
      notes: data['notes'],
      symptoms: data['symptoms']?.split(',') ?? [],
      mood: data['mood'],
      createdAt: DateTime.parse(data['created_at']),
      updatedAt: DateTime.parse(data['updated_at']),
    )).toList();

    // Load daily logs (symptoms)
    final dailyData = await _db.getDailyLogs();
    _dailyLogs = dailyData.map((data) {
      final decodedData = data['data'] != null ? Map<String, dynamic>.from(const JsonDecoder().convert(data['data'])) : {};
      return DailyLog(
        id: data['id'],
        date: DateTime.parse(data['date']),
        mood: decodedData['mood'],
        // Map flow from data or use default
        symptoms: List<String>.from(decodedData['symptoms'] ?? []),
        notes: decodedData['notes'],
        createdAt: DateTime.parse(data['created_at']),
        updatedAt: DateTime.parse(data['updated_at']),
      );
    }).toList();
  }

  Future<void> _loadPregnancyData() async {
    final pregnancyData = await _db.getActivePregnancy();
    
    if (pregnancyData != null) {
      _activePregnancy = Pregnancy(
        id: pregnancyData['id'],
        lmpDate: DateTime.parse(pregnancyData['last_menstrual_period']),
        activeDueDate: DateTime.parse(pregnancyData['due_date']),
        ultrasoundDueDate: pregnancyData['confirmed_due_date'] != null
            ? DateTime.parse(pregnancyData['confirmed_due_date'])
            : null,
        isActive: pregnancyData['is_active'] == 1,
        notes: pregnancyData['notes'],
        createdAt: DateTime.parse(pregnancyData['created_at']),
        updatedAt: DateTime.parse(pregnancyData['updated_at']),
      );

      // Load kick count sessions
      final kickData = await _db.getKickCountSessions(_activePregnancy!.id);
      _kickCountSessions = kickData.map((data) => KickCountSession(
        id: data['id'],
        pregnancyId: data['pregnancy_id'],
        startTime: DateTime.parse(data['start_time']),
        endTime: data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
        kickCount: data['kick_count'],
        kickTimes: data['kick_times']?.split(',').map((t) => DateTime.parse(t)).toList() ?? [],
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();

      // Load contraction logs
      final contractionData = await _db.getContractionLogs(_activePregnancy!.id);
      _contractionLogs = contractionData.map((data) => ContractionLog(
        id: data['id'],
        pregnancyId: data['pregnancy_id'],
        startTime: DateTime.parse(data['start_time']),
        endTime: data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
        intensity: data['intensity'],
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();

      // Load weight logs
      final weightData = await _db.getWeightLogs();
      _weightLogs = weightData.map((data) => WeightLog(
        id: data['id'],
        pregnancyId: _activePregnancy!.id,
        date: DateTime.parse(data['date']),
        weight: data['weight'],
        unit: data['unit'] ?? 'kg',
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();
    }
  }

  Future<void> _loadPostpartumData() async {
    final postpartumData = await _db.getActivePostpartum();
    
    if (postpartumData != null) {
      _activePostpartum = PostpartumRecord(
        id: postpartumData['id'],
        deliveryDate: DateTime.parse(postpartumData['delivery_date']),
        babyName: postpartumData['baby_name'],
        isActive: postpartumData['is_active'] == 1,
        notes: postpartumData['notes'],
        createdAt: DateTime.parse(postpartumData['created_at']),
        updatedAt: DateTime.parse(postpartumData['updated_at']),
      );

      // Load feeding logs
      final feedingData = await _db.getFeedingLogs(_activePostpartum!.id);
      _feedingLogs = feedingData.map((data) => FeedingLog(
        id: data['id'],
        postpartumId: data['postpartum_id'],
        date: DateTime.parse(data['start_time']),
        feedingType: FeedingType.values.firstWhere(
          (f) => f.name == data['feeding_type'],
          orElse: () => FeedingType.breastfeeding,
        ),
        startTime: DateTime.parse(data['start_time']),
        endTime: data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
        durationMinutes: data['duration_minutes'],
        side: data['side'],
        amountMl: data['amount_ml']?.toDouble(),
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();

      // Load diaper logs
      final diaperData = await _db.getDiaperLogs(_activePostpartum!.id);
      _diaperLogs = diaperData.map((data) => DiaperLog(
        id: data['id'],
        postpartumId: data['postpartum_id'],
        time: DateTime.parse(data['time']),
        diaperType: data['diaper_type'],
        stoolColor: data['stool_color'],
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();

      // Load baby sleep logs
      final sleepData = await _db.getBabySleepLogs(_activePostpartum!.id);
      _babySleepLogs = sleepData.map((data) => BabySleepLog(
        id: data['id'],
        postpartumId: data['postpartum_id'],
        date: DateTime.parse(data['start_time']),
        startTime: DateTime.parse(data['start_time']),
        endTime: data['end_time'] != null ? DateTime.parse(data['end_time']) : null,
        durationMinutes: data['duration_minutes'],
        quality: data['quality'],
        notes: data['notes'],
        createdAt: DateTime.parse(data['created_at']),
      )).toList();
    }
  }

  Future<void> _loadMoodLogs() async {
    final moodData = await _db.getMoodLogs(limit: 30);
    _moodLogs = moodData.map((data) => MoodLog(
      id: data['id'],
      date: DateTime.parse(data['date']),
      mood: data['mood'],
      energyLevel: data['energy_level'],
      anxietyLevel: data['anxiety_level'],
      notes: data['notes'],
      createdAt: DateTime.parse(data['created_at']),
    )).toList();
  }

  Future<void> _loadAppointments() async {
    final appointmentData = await _db.getAppointments();
    _appointments = appointmentData.map((data) => Appointment(
      id: data['id'],
      title: data['title'],
      dateTime: DateTime.parse(data['date_time']),
      location: data['location'],
      doctorName: data['doctor_name'],
      type: data['appointment_type'] ?? 'General',
      notes: data['notes'],
      reminderMinutes: data['reminder_enabled'] == 1 ? 60 : null,
      createdAt: DateTime.parse(data['created_at']),
    )).toList();
  }

  // ============ Mode Management ============

  Future<void> setCurrentMode(UserMode mode) async {
    _currentMode = mode;
    await _storage.setCurrentMode(mode.name);
    notifyListeners();
  }

  Future<void> updateNotificationSettings(bool enabled) async {
    _userProfile = _userProfile?.copyWith(notificationsEnabled: enabled);
    await _db.saveUserProfile({
      'notifications_enabled': enabled ? 1 : 0,
    });
    notifyListeners();
  }

  // ============ Onboarding ============

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingCompleted(true);
    _userProfile = _userProfile?.copyWith(onboardingCompleted: true) ??
        UserProfile(id: _uuid.v4(), onboardingCompleted: true);
    
    await _db.saveUserProfile({
      'name': _userProfile?.name,
      'onboarding_completed': 1,
      'default_cycle_length': _userProfile?.defaultCycleLength ?? 28,
      'default_period_length': _userProfile?.defaultPeriodLength ?? 5,
    });
    
    notifyListeners();
  }

  // ============ Period Log Methods ============

  Future<void> addPeriodLog(PeriodLog log) async {
    await _db.insertPeriodLog({
      'id': log.id,
      'period_start_date': log.periodStartDate.toIso8601String(),
      'period_end_date': log.periodEndDate?.toIso8601String(),
      'flow_intensity': log.flowIntensity.name,
      'notes': log.notes,
      'symptoms': log.symptoms.join(','),
      'mood': log.mood,
      'created_at': log.createdAt.toIso8601String(),
      'updated_at': log.updatedAt.toIso8601String(),
    });
    
    _periodLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> updatePeriodLog(PeriodLog log) async {
    await _db.updatePeriodLog(log.id, {
      'period_start_date': log.periodStartDate.toIso8601String(),
      'period_end_date': log.periodEndDate?.toIso8601String(),
      'flow_intensity': log.flowIntensity.name,
      'notes': log.notes,
      'symptoms': log.symptoms.join(','),
      'mood': log.mood,
      'updated_at': DateTime.now().toIso8601String(),
    });
    
    final index = _periodLogs.indexWhere((l) => l.id == log.id);
    if (index != -1) {
      _periodLogs[index] = log;
    }
    notifyListeners();
  }

  Future<void> deletePeriodLog(String id) async {
    await _db.deletePeriodLog(id);
    _periodLogs.removeWhere((l) => l.id == id);
    notifyListeners();
  }

  // ============ Pregnancy Methods ============

  Future<void> startPregnancy(DateTime lmp) async {
    final id = _uuid.v4();
    final dueDate = lmp.add(const Duration(days: 280));
    final now = DateTime.now();
    
    _activePregnancy = Pregnancy(
      id: id,
      lmpDate: lmp,
      activeDueDate: dueDate,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
    
    await _db.insertPregnancy({
      'id': id,
      'last_menstrual_period': lmp.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'is_active': 1,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });
    
    await setCurrentMode(UserMode.pregnancy);
    notifyListeners();
  }

  Future<void> addKickCountSession(KickCountSession session) async {
    await _db.insertKickCountSession({
      'id': session.id,
      'pregnancy_id': session.pregnancyId,
      'start_time': session.startTime.toIso8601String(),
      'end_time': session.endTime?.toIso8601String(),
      'kick_count': session.kickCount,
      'kick_times': session.kickTimes.map((t) => t.toIso8601String()).join(','),
      'notes': session.notes,
      'created_at': session.createdAt.toIso8601String(),
    });
    
    _kickCountSessions.insert(0, session);
    notifyListeners();
  }

  Future<void> updateKickCountSession(KickCountSession session) async {
    await _db.updateKickCountSession(session.id, {
      'end_time': session.endTime?.toIso8601String(),
      'kick_count': session.kickCount,
      'kick_times': session.kickTimes.map((t) => t.toIso8601String()).join(','),
      'notes': session.notes,
    });
    
    final index = _kickCountSessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _kickCountSessions[index] = session;
    }
    notifyListeners();
  }

  Future<void> addContractionLog(ContractionLog log) async {
    await _db.insertContractionLog({
      'id': log.id,
      'pregnancy_id': log.pregnancyId,
      'start_time': log.startTime.toIso8601String(),
      'end_time': log.endTime?.toIso8601String(),
      'intensity': log.intensity,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _contractionLogs.insert(0, log);
    notifyListeners();
  }

  // ============ Postpartum Methods ============

  Future<void> startPostpartum(DateTime deliveryDate) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    
    _activePostpartum = PostpartumRecord(
      id: id,
      deliveryDate: deliveryDate,
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
    
    await _db.insertPostpartum({
      'id': id,
      'delivery_date': deliveryDate.toIso8601String(),
      'is_active': 1,
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });
    
    await setCurrentMode(UserMode.postpartum);
    notifyListeners();
  }

  Future<void> addFeedingLog(FeedingLog log) async {
    await _db.insertFeedingLog({
      'id': log.id,
      'postpartum_id': log.postpartumId,
      'feeding_type': log.feedingType.name,
      'start_time': log.startTime.toIso8601String(),
      'end_time': log.endTime?.toIso8601String(),
      'duration_minutes': log.durationMinutes,
      'side': log.side,
      'amount_ml': log.amountMl,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _feedingLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> addDiaperLog(DiaperLog log) async {
    await _db.insertDiaperLog({
      'id': log.id,
      'postpartum_id': log.postpartumId,
      'time': log.time.toIso8601String(),
      'diaper_type': log.diaperType,
      'stool_color': log.stoolColor,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _diaperLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> addBabySleepLog(BabySleepLog log) async {
    await _db.insertBabySleepLog({
      'id': log.id,
      'postpartum_id': log.postpartumId,
      'start_time': log.startTime.toIso8601String(),
      'end_time': log.endTime?.toIso8601String(),
      'duration_minutes': log.durationMinutes,
      'quality': log.quality,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _babySleepLogs.insert(0, log);
    notifyListeners();
  }

  // ============ Mood Logging ============

  Future<void> addMoodLog(MoodLog log) async {
    await _db.insertMoodLog({
      'id': log.id,
      'date': log.date.toIso8601String(),
      'mood': log.mood,
      'energy_level': log.energyLevel,
      'anxiety_level': log.anxietyLevel,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _moodLogs.insert(0, log);
    notifyListeners();
  }

  // ============ Additional Logging Methods ============

  Future<void> addWeightLog(WeightLog log) async {
    await _db.insertWeightLog({
      'id': log.id,
      'date': log.date.toIso8601String(),
      'weight': log.weight,
      'unit': log.unit,
      'notes': log.notes,
      'created_at': log.createdAt.toIso8601String(),
    });
    
    _weightLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> addAppointment(Appointment apt) async {
    await _db.insertAppointment({
      'id': apt.id,
      'title': apt.title,
      'date_time': apt.dateTime.toIso8601String(),
      'location': apt.location,
      'doctor_name': apt.doctorName,
      'appointment_type': apt.type,
      'notes': apt.notes,
      'reminder_enabled': apt.reminderMinutes != null ? 1 : 0,
      'created_at': apt.createdAt.toIso8601String(),
    });
    
    _appointments.add(apt);
    _appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> addDailyLog(DailyLog log) async {
    final data = {
      'mood': log.mood,
      'flow': log.flow?.name,
      'symptoms': log.symptoms,
      'notes': log.notes,
    };
    
    await _db.insertDailyLog({
      'id': log.id,
      'date': log.date.toIso8601String(),
      'log_type': 'symptoms',
      'data': const JsonEncoder().convert(data),
      'created_at': log.createdAt.toIso8601String(),
      'updated_at': log.updatedAt.toIso8601String(),
    });
    
    _dailyLogs.insert(0, log);
    notifyListeners();
  }

  // ============ Data Management ============

  Future<Map<String, dynamic>> exportAllData() async {
    return await _db.exportAllData();
  }

  Future<void> deleteAllData() async {
    await _db.deleteAllData();
    await _storage.clearUserData();
    
    _periodLogs.clear();
    _activePregnancy = null;
    _kickCountSessions.clear();
    _contractionLogs.clear();
    _activePostpartum = null;
    _feedingLogs.clear();
    _diaperLogs.clear();
    _babySleepLogs.clear();
    _moodLogs.clear();
    _weightLogs.clear();
    _appointments.clear();
    _dailyLogs.clear();
    _userProfile = UserProfile(id: _uuid.v4());
    _currentMode = UserMode.period;
    
    _currentMode = UserMode.period;
    
    notifyListeners();
  }
}

// DailyLog, WeightLog, and Appointment classes have been moved to additional_models.dart and period_models.dart
