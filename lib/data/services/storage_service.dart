import 'package:shared_preferences/shared_preferences.dart';

/// Storage Service for simple key-value pairs
/// Uses SharedPreferences for quick access settings and preferences
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ============ Keys ============
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyCurrentMode = 'current_mode';
  static const String keyThemeMode = 'theme_mode';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyPeriodReminders = 'period_reminders';
  static const String keyFertilityAlerts = 'fertility_alerts';
  static const String keyDefaultCycleLength = 'default_cycle_length';
  static const String keyDefaultPeriodLength = 'default_period_length';
  static const String keyLastSyncTime = 'last_sync_time';
  static const String keyFirstLaunchDate = 'first_launch_date';
  static const String keyLastOpenDate = 'last_open_date';
  static const String keyTotalAppOpens = 'total_app_opens';
  static const String keyUserName = 'user_name';
  static const String keyUserDateOfBirth = 'user_date_of_birth';

  // ============ Onboarding ============
  
  Future<bool> isOnboardingCompleted() async {
    final p = await prefs;
    return p.getBool(keyOnboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final p = await prefs;
    await p.setBool(keyOnboardingCompleted, value);
  }

  // ============ User Mode ============

  Future<String> getCurrentMode() async {
    final p = await prefs;
    return p.getString(keyCurrentMode) ?? 'period';
  }

  Future<void> setCurrentMode(String mode) async {
    final p = await prefs;
    await p.setString(keyCurrentMode, mode);
  }

  // ============ Theme ============

  Future<String> getThemeMode() async {
    final p = await prefs;
    return p.getString(keyThemeMode) ?? 'dark';
  }

  Future<void> setThemeMode(String mode) async {
    final p = await prefs;
    await p.setString(keyThemeMode, mode);
  }

  // ============ Notifications ============

  Future<bool> areNotificationsEnabled() async {
    final p = await prefs;
    return p.getBool(keyNotificationsEnabled) ?? true;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final p = await prefs;
    await p.setBool(keyNotificationsEnabled, value);
  }

  Future<bool> arePeriodRemindersEnabled() async {
    final p = await prefs;
    return p.getBool(keyPeriodReminders) ?? true;
  }

  Future<void> setPeriodRemindersEnabled(bool value) async {
    final p = await prefs;
    await p.setBool(keyPeriodReminders, value);
  }

  Future<bool> areFertilityAlertsEnabled() async {
    final p = await prefs;
    return p.getBool(keyFertilityAlerts) ?? false;
  }

  Future<void> setFertilityAlertsEnabled(bool value) async {
    final p = await prefs;
    await p.setBool(keyFertilityAlerts, value);
  }

  // ============ Cycle Settings ============

  Future<int> getDefaultCycleLength() async {
    final p = await prefs;
    return p.getInt(keyDefaultCycleLength) ?? 28;
  }

  Future<void> setDefaultCycleLength(int days) async {
    final p = await prefs;
    await p.setInt(keyDefaultCycleLength, days);
  }

  Future<int> getDefaultPeriodLength() async {
    final p = await prefs;
    return p.getInt(keyDefaultPeriodLength) ?? 5;
  }

  Future<void> setDefaultPeriodLength(int days) async {
    final p = await prefs;
    await p.setInt(keyDefaultPeriodLength, days);
  }

  // ============ User Info ============

  Future<String?> getUserName() async {
    final p = await prefs;
    return p.getString(keyUserName);
  }

  Future<void> setUserName(String name) async {
    final p = await prefs;
    await p.setString(keyUserName, name);
  }

  Future<String?> getUserDateOfBirth() async {
    final p = await prefs;
    return p.getString(keyUserDateOfBirth);
  }

  Future<void> setUserDateOfBirth(String dob) async {
    final p = await prefs;
    await p.setString(keyUserDateOfBirth, dob);
  }

  // ============ App Usage Stats ============

  Future<void> recordAppOpen() async {
    final p = await prefs;
    
    // Record first launch if not set
    if (p.getString(keyFirstLaunchDate) == null) {
      await p.setString(keyFirstLaunchDate, DateTime.now().toIso8601String());
    }
    
    // Update last open date
    await p.setString(keyLastOpenDate, DateTime.now().toIso8601String());
    
    // Increment total opens
    final currentOpens = p.getInt(keyTotalAppOpens) ?? 0;
    await p.setInt(keyTotalAppOpens, currentOpens + 1);
  }

  Future<String?> getFirstLaunchDate() async {
    final p = await prefs;
    return p.getString(keyFirstLaunchDate);
  }

  Future<String?> getLastOpenDate() async {
    final p = await prefs;
    return p.getString(keyLastOpenDate);
  }

  Future<int> getTotalAppOpens() async {
    final p = await prefs;
    return p.getInt(keyTotalAppOpens) ?? 0;
  }

  // ============ Sync ============

  Future<String?> getLastSyncTime() async {
    final p = await prefs;
    return p.getString(keyLastSyncTime);
  }

  Future<void> setLastSyncTime(String time) async {
    final p = await prefs;
    await p.setString(keyLastSyncTime, time);
  }

  // ============ Clear All ============

  Future<void> clearAll() async {
    final p = await prefs;
    await p.clear();
  }

  /// Clear all except essential app settings
  Future<void> clearUserData() async {
    final p = await prefs;
    
    // Preserve app settings
    final themeMode = await getThemeMode();
    final notificationsEnabled = await areNotificationsEnabled();
    
    await p.clear();
    
    // Restore app settings
    await setThemeMode(themeMode);
    await setNotificationsEnabled(notificationsEnabled);
  }
}
