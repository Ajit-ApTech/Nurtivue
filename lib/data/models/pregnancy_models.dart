import '../../core/constants/app_constants.dart';

/// Pregnancy Model
class Pregnancy {
  final String id;
  final String? userId;
  final DateTime lmpDate; // Last Menstrual Period
  final DateTime? ultrasoundDueDate;
  final DateTime activeDueDate; // Either LMP or ultrasound-based
  final DateTime? deliveryDate;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Pregnancy({
    required this.id,
    this.userId,
    required this.lmpDate,
    this.ultrasoundDueDate,
    required this.activeDueDate,
    this.deliveryDate,
    this.isActive = true,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate current gestational weeks and days
  Map<String, int> get gestationalAge {
    final now = DateTime.now();
    final diff = now.difference(lmpDate);
    final totalDays = diff.inDays;
    final weeks = totalDays ~/ 7;
    final days = totalDays % 7;
    return {'weeks': weeks, 'days': days};
  }

  /// Get current week number
  int get currentWeek => gestationalAge['weeks'] ?? 0;

  /// Get current day of the week
  int get currentDay => gestationalAge['days'] ?? 0;

  /// Get formatted gestational age string (e.g., "18w 3d")
  String get gestationalAgeString {
    final age = gestationalAge;
    return '${age['weeks']}w ${age['days']}d';
  }

  /// Get current trimester
  Trimester get currentTrimester {
    final weeks = currentWeek;
    if (weeks <= AppConstants.firstTrimesterEnd) {
      return Trimester.first;
    } else if (weeks <= AppConstants.secondTrimesterEnd) {
      return Trimester.second;
    } else {
      return Trimester.third;
    }
  }

  /// Get trimester name
  String get trimesterName {
    switch (currentTrimester) {
      case Trimester.first:
        return 'First Trimester';
      case Trimester.second:
        return 'Second Trimester';
      case Trimester.third:
        return 'Third Trimester';
    }
  }

  /// Get days until due date
  int get daysUntilDue {
    final now = DateTime.now();
    return activeDueDate.difference(now).inDays;
  }

  /// Alias for daysUntilDue used in UI
  int get daysUntilDueDate => daysUntilDue;

  /// Get weeks until due date
  int get weeksUntilDue => daysUntilDue ~/ 7;

  /// Get baby size for current week
  Map<String, String>? get currentBabySize {
    return AppConstants.babySizeByWeek[currentWeek];
  }

  /// Calculate due date from LMP (add 280 days / 40 weeks)
  static DateTime calculateDueDateFromLmp(DateTime lmp) {
    return lmp.add(const Duration(days: 280));
  }

  /// Check if pregnancy is past due date
  bool get isPastDue {
    final now = DateTime.now();
    return now.isAfter(activeDueDate);
  }

  /// Get progress percentage (0-100)
  double get progressPercentage {
    final totalDays = 280; // 40 weeks
    final elapsed = DateTime.now().difference(lmpDate).inDays;
    return (elapsed / totalDays * 100).clamp(0, 100);
  }

  Pregnancy copyWith({
    String? id,
    String? userId,
    DateTime? lmpDate,
    DateTime? ultrasoundDueDate,
    DateTime? activeDueDate,
    DateTime? deliveryDate,
    bool? isActive,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Pregnancy(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      lmpDate: lmpDate ?? this.lmpDate,
      ultrasoundDueDate: ultrasoundDueDate ?? this.ultrasoundDueDate,
      activeDueDate: activeDueDate ?? this.activeDueDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'lmpDate': lmpDate.toIso8601String(),
      'ultrasoundDueDate': ultrasoundDueDate?.toIso8601String(),
      'activeDueDate': activeDueDate.toIso8601String(),
      'deliveryDate': deliveryDate?.toIso8601String(),
      'isActive': isActive,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Pregnancy.fromJson(Map<String, dynamic> json) {
    return Pregnancy(
      id: json['id'],
      userId: json['userId'],
      lmpDate: DateTime.parse(json['lmpDate']),
      ultrasoundDueDate: json['ultrasoundDueDate'] != null
          ? DateTime.parse(json['ultrasoundDueDate'])
          : null,
      activeDueDate: DateTime.parse(json['activeDueDate']),
      deliveryDate: json['deliveryDate'] != null
          ? DateTime.parse(json['deliveryDate'])
          : null,
      isActive: json['isActive'] ?? true,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

/// Kick Count Session Model
class KickCountSession {
  final String id;
  final String pregnancyId;
  final DateTime startTime;
  final DateTime? endTime;
  final int kickCount;
  final List<DateTime> kickTimes;
  final String? notes;
  final DateTime createdAt;

  KickCountSession({
    required this.id,
    required this.pregnancyId,
    required this.startTime,
    this.endTime,
    this.kickCount = 0,
    this.kickTimes = const [],
    this.notes,
    required this.createdAt,
  });

  KickCountSession copyWith({
    DateTime? endTime,
    int? kickCount,
    List<DateTime>? kickTimes,
    String? notes,
  }) {
    return KickCountSession(
      id: id,
      pregnancyId: pregnancyId,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      kickCount: kickCount ?? this.kickCount,
      kickTimes: kickTimes ?? this.kickTimes,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancyId': pregnancyId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'kickCount': kickCount,
      'kickTimes': kickTimes.map((e) => e.toIso8601String()).toList(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory KickCountSession.fromJson(Map<String, dynamic> json) {
    return KickCountSession(
      id: json['id'],
      pregnancyId: json['pregnancyId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      kickCount: json['kickCount'],
      kickTimes: (json['kickTimes'] as List?)?.map((e) => DateTime.parse(e)).toList() ?? [],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Contraction Log Model
class ContractionLog {
  final String id;
  final String pregnancyId;
  final DateTime startTime;
  final DateTime? endTime;
  final String? intensity;
  final String? notes;
  final DateTime createdAt;

  ContractionLog({
    required this.id,
    required this.pregnancyId,
    required this.startTime,
    this.endTime,
    this.intensity,
    this.notes,
    required this.createdAt,
  });

  int get durationSeconds {
    if (endTime == null) return 0;
    return endTime!.difference(startTime).inSeconds;
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancyId': pregnancyId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'intensity': intensity,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ContractionLog.fromJson(Map<String, dynamic> json) {
    return ContractionLog(
      id: json['id'],
      pregnancyId: json['pregnancyId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      intensity: json['intensity'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Pregnancy Appointment Model
class PregnancyAppointment {
  final String id;
  final String pregnancyId;
  final String title;
  final String? description;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String appointmentType;
  final bool isCompleted;
  final String? notes;
  final DateTime createdAt;

  PregnancyAppointment({
    required this.id,
    required this.pregnancyId,
    required this.title,
    this.description,
    required this.scheduledDate,
    this.completedDate,
    required this.appointmentType,
    this.isCompleted = false,
    this.notes,
    required this.createdAt,
  });

  /// Check if appointment is upcoming
  bool get isUpcoming {
    final now = DateTime.now();
    return !isCompleted && scheduledDate.isAfter(now);
  }

  /// Get days until appointment
  int get daysUntil {
    final now = DateTime.now();
    return scheduledDate.difference(now).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancyId': pregnancyId,
      'title': title,
      'description': description,
      'scheduledDate': scheduledDate.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'appointmentType': appointmentType,
      'isCompleted': isCompleted,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PregnancyAppointment.fromJson(Map<String, dynamic> json) {
    return PregnancyAppointment(
      id: json['id'],
      pregnancyId: json['pregnancyId'],
      title: json['title'],
      description: json['description'],
      scheduledDate: DateTime.parse(json['scheduledDate']),
      completedDate: json['completedDate'] != null 
          ? DateTime.parse(json['completedDate']) 
          : null,
      appointmentType: json['appointmentType'],
      isCompleted: json['isCompleted'] ?? false,
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Pregnancy Photo Model
class PregnancyPhoto {
  final String id;
  final String pregnancyId;
  final DateTime date;
  final int weekNumber;
  final String imagePath;
  final String? caption;
  final DateTime createdAt;

  PregnancyPhoto({
    required this.id,
    required this.pregnancyId,
    required this.date,
    required this.weekNumber,
    required this.imagePath,
    this.caption,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancyId': pregnancyId,
      'date': date.toIso8601String(),
      'weekNumber': weekNumber,
      'imagePath': imagePath,
      'caption': caption,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PregnancyPhoto.fromJson(Map<String, dynamic> json) {
    return PregnancyPhoto(
      id: json['id'],
      pregnancyId: json['pregnancyId'],
      date: DateTime.parse(json['date']),
      weekNumber: json['weekNumber'],
      imagePath: json['imagePath'],
      caption: json['caption'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Weekly Development Info Model
class WeeklyDevelopment {
  final int week;
  final String babySize;
  final String babyLength;
  final String developmentHighlights;
  final List<String> whatToExpect;
  final List<String> tips;
  final String? trimester;

  WeeklyDevelopment({
    required this.week,
    required this.babySize,
    required this.babyLength,
    required this.developmentHighlights,
    required this.whatToExpect,
    required this.tips,
    this.trimester,
  });
}
