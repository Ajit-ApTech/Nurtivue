import '../../core/constants/app_constants.dart';

class WeightLog {
  final String id;
  final String pregnancyId;
  final DateTime date;
  final double weight;
  final String unit;
  final String? notes;
  final DateTime createdAt;

  WeightLog({
    required this.id,
    required this.pregnancyId,
    required this.date,
    required this.weight,
    this.unit = 'kg',
    this.notes,
    required this.createdAt,
  });
}

class Appointment {
  final String id;
  final String title;
  final DateTime dateTime;
  final String? location;
  final String? doctorName;
  final String type;
  final String? notes;
  final int? reminderMinutes;
  final DateTime createdAt;

  Appointment({
    required this.id,
    required this.title,
    required this.dateTime,
    this.location,
    this.doctorName,
    required this.type,
    this.notes,
    this.reminderMinutes,
    required this.createdAt,
  });
}

class UserProfile {
  final String id;
  final String? name;
  final DateTime? dateOfBirth;
  final UserMode currentMode;
  final int defaultCycleLength;
  final int defaultPeriodLength;
  final bool notificationsEnabled;
  final bool onboardingCompleted;

  UserProfile({
    required this.id,
    this.name,
    this.dateOfBirth,
    this.currentMode = UserMode.period,
    this.defaultCycleLength = 28,
    this.defaultPeriodLength = 5,
    this.notificationsEnabled = true,
    this.onboardingCompleted = false,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    DateTime? dateOfBirth,
    UserMode? currentMode,
    int? defaultCycleLength,
    int? defaultPeriodLength,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      currentMode: currentMode ?? this.currentMode,
      defaultCycleLength: defaultCycleLength ?? this.defaultCycleLength,
      defaultPeriodLength: defaultPeriodLength ?? this.defaultPeriodLength,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class MoodLog {
  final String id;
  final DateTime date;
  final String mood;
  final int? energyLevel;
  final int? anxietyLevel;
  final String? notes;
  final DateTime createdAt;

  MoodLog({
    required this.id,
    required this.date,
    required this.mood,
    this.energyLevel,
    this.anxietyLevel,
    this.notes,
    required this.createdAt,
  });
}
