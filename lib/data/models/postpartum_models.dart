import '../../core/constants/app_constants.dart';

/// Postpartum Record Model
class PostpartumRecord {
  final String id;
  final String? pregnancyId;
  final DateTime deliveryDate;
  final String? deliveryType; // vaginal, cesarean
  final bool isActive;
  final String? babyName;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  PostpartumRecord({
    required this.id,
    this.pregnancyId,
    required this.deliveryDate,
    this.deliveryType,
    this.isActive = true,
    this.babyName,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get current postpartum week
  int get currentWeek {
    final now = DateTime.now();
    final days = now.difference(deliveryDate).inDays;
    return (days / 7).ceil();
  }

  /// Get current postpartum day
  int get currentDay {
    final now = DateTime.now();
    return now.difference(deliveryDate).inDays;
  }

  /// Get postpartum phase
  PostpartumPhase get currentPhase {
    final week = currentWeek;
    if (week <= AppConstants.acutePostpartumWeeks) {
      return PostpartumPhase.acute;
    } else if (week <= AppConstants.earlyPostpartumWeeks) {
      return PostpartumPhase.early;
    } else if (week <= AppConstants.midPostpartumWeeks) {
      return PostpartumPhase.mid;
    } else {
      return PostpartumPhase.extended;
    }
  }

  /// Get phase name
  String get phaseName {
    switch (currentPhase) {
      case PostpartumPhase.acute:
        return 'Acute Postpartum (Week 1-2)';
      case PostpartumPhase.early:
        return 'Early Postpartum (Week 3-6)';
      case PostpartumPhase.mid:
        return 'Mid Postpartum (Week 7-12)';
      case PostpartumPhase.extended:
        return 'Extended Postpartum (12+ Weeks)';
    }
  }

  /// Get formatted age string
  String get postpartumAgeString {
    final week = currentWeek;
    final dayInWeek = currentDay % 7;
    if (week == 0) {
      return 'Day $currentDay';
    }
    return 'Week $week, Day $dayInWeek';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancyId': pregnancyId,
      'deliveryDate': deliveryDate.toIso8601String(),
      'deliveryType': deliveryType,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory PostpartumRecord.fromJson(Map<String, dynamic> json) {
    return PostpartumRecord(
      id: json['id'],
      pregnancyId: json['pregnancyId'],
      deliveryDate: DateTime.parse(json['deliveryDate']),
      deliveryType: json['deliveryType'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

/// Maternal Recovery Log Model
class MaternalRecoveryLog {
  final String id;
  final String postpartumId;
  final DateTime date;
  final String? lochiaColor;
  final String? lochiaFlow;
  final bool hasClots;
  final int? painLevel; // 1-5
  final String? painLocation;
  final String? incisionStatus;
  final bool hydratedToday;
  final int? sleepHours;
  final int? moodLevel; // 1-5
  final List<String> symptoms;
  final String? notes;
  final DateTime createdAt;

  MaternalRecoveryLog({
    required this.id,
    required this.postpartumId,
    required this.date,
    this.lochiaColor,
    this.lochiaFlow,
    this.hasClots = false,
    this.painLevel,
    this.painLocation,
    this.incisionStatus,
    this.hydratedToday = false,
    this.sleepHours,
    this.moodLevel,
    this.symptoms = const [],
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'date': date.toIso8601String(),
      'lochiaColor': lochiaColor,
      'lochiaFlow': lochiaFlow,
      'hasClots': hasClots,
      'painLevel': painLevel,
      'painLocation': painLocation,
      'incisionStatus': incisionStatus,
      'hydratedToday': hydratedToday,
      'sleepHours': sleepHours,
      'moodLevel': moodLevel,
      'symptoms': symptoms,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MaternalRecoveryLog.fromJson(Map<String, dynamic> json) {
    return MaternalRecoveryLog(
      id: json['id'],
      postpartumId: json['postpartumId'],
      date: DateTime.parse(json['date']),
      lochiaColor: json['lochiaColor'],
      lochiaFlow: json['lochiaFlow'],
      hasClots: json['hasClots'] ?? false,
      painLevel: json['painLevel'],
      painLocation: json['painLocation'],
      incisionStatus: json['incisionStatus'],
      hydratedToday: json['hydratedToday'] ?? false,
      sleepHours: json['sleepHours'],
      moodLevel: json['moodLevel'],
      symptoms: List<String>.from(json['symptoms'] ?? []),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Feeding Log Model
class FeedingLog {
  final String id;
  final String postpartumId;
  final DateTime date;
  final DateTime startTime;
  final DateTime? endTime;
  final FeedingType feedingType;
  final String? side; // left, right, both
  final int? durationMinutes;
  final double? amountMl; // for bottle feeding
  final String? formulaType;
  final String? notes;
  final DateTime createdAt;

  FeedingLog({
    required this.id,
    required this.postpartumId,
    required this.date,
    required this.startTime,
    this.endTime,
    required this.feedingType,
    this.side,
    this.durationMinutes,
    this.amountMl,
    this.formulaType,
    this.notes,
    required this.createdAt,
  });

  /// Get formatted duration
  String get durationString {
    if (durationMinutes == null) return '-';
    return '$durationMinutes min';
  }

  /// Get formatted amount
  String get amountString {
    if (amountMl == null) return '-';
    return '${amountMl!.toStringAsFixed(0)} ml';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'feedingType': feedingType.index,
      'side': side,
      'durationMinutes': durationMinutes,
      'amountMl': amountMl,
      'formulaType': formulaType,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FeedingLog.fromJson(Map<String, dynamic> json) {
    return FeedingLog(
      id: json['id'],
      postpartumId: json['postpartumId'],
      date: DateTime.parse(json['date']),
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      feedingType: FeedingType.values[json['feedingType']],
      side: json['side'],
      durationMinutes: json['durationMinutes'],
      amountMl: json['amountMl']?.toDouble(),
      formulaType: json['formulaType'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Diaper Log Model
class DiaperLog {
  final String id;
  final String postpartumId;
  final DateTime time;
  final String diaperType;
  final String? stoolColor;
  final String? notes;
  final DateTime createdAt;

  DiaperLog({
    required this.id,
    required this.postpartumId,
    required this.time,
    required this.diaperType,
    this.stoolColor,
    this.notes,
    required this.createdAt,
  });

  /// Get diaper type string
  String get typeString => diaperType;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'time': time.toIso8601String(),
      'diaperType': diaperType,
      'stoolColor': stoolColor,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DiaperLog.fromJson(Map<String, dynamic> json) {
    return DiaperLog(
      id: json['id'],
      postpartumId: json['postpartumId'],
      time: DateTime.parse(json['time']),
      diaperType: json['diaperType'],
      stoolColor: json['stoolColor'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Baby Sleep Log Model
class BabySleepLog {
  final String id;
  final String postpartumId;
  final DateTime date;
  final DateTime startTime;
  final DateTime? endTime;
  final int? durationMinutes;
  final String? quality;
  final String? notes;
  final DateTime createdAt;

  BabySleepLog({
    required this.id,
    required this.postpartumId,
    required this.date,
    required this.startTime,
    this.endTime,
    this.durationMinutes,
    this.quality,
    this.notes,
    required this.createdAt,
  });

  /// Get sleep duration
  Duration get duration {
    if (endTime == null) {
      return DateTime.now().difference(startTime);
    }
    return endTime!.difference(startTime);
  }

  /// Get formatted duration
  String get durationString {
    final d = duration;
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
      'quality': quality,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BabySleepLog.fromJson(Map<String, dynamic> json) {
    return BabySleepLog(
      id: json['id'],
      postpartumId: json['postpartumId'],
      date: DateTime.parse(json['date']),
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      durationMinutes: json['durationMinutes'],
      quality: json['quality'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Mental Health Screening Model (Edinburgh Postnatal Depression Scale)
class MentalHealthScreening {
  final String id;
  final String postpartumId;
  final DateTime date;
  final String questionnaireType; // EPDS
  final Map<int, int> answers; // question number -> score
  final int totalScore;
  final String riskLevel; // Low, Moderate, High
  final String? notes;
  final DateTime createdAt;

  MentalHealthScreening({
    required this.id,
    required this.postpartumId,
    required this.date,
    this.questionnaireType = 'EPDS',
    required this.answers,
    required this.totalScore,
    required this.riskLevel,
    this.notes,
    required this.createdAt,
  });

  /// Get risk level from EPDS score
  static String getRiskLevel(int score) {
    if (score <= 9) return 'Low';
    if (score <= 12) return 'Moderate';
    return 'High';
  }

  /// Get risk color
  String get riskColor {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return 'green';
      case 'moderate':
        return 'yellow';
      case 'high':
        return 'red';
      default:
        return 'gray';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'date': date.toIso8601String(),
      'questionnaireType': questionnaireType,
      'answers': answers.map((key, value) => MapEntry(key.toString(), value)),
      'totalScore': totalScore,
      'riskLevel': riskLevel,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MentalHealthScreening.fromJson(Map<String, dynamic> json) {
    final answersRaw = json['answers'] as Map<String, dynamic>;
    final answers = answersRaw.map((key, value) => MapEntry(int.parse(key), value as int));
    
    return MentalHealthScreening(
      id: json['id'],
      postpartumId: json['postpartumId'],
      date: DateTime.parse(json['date']),
      questionnaireType: json['questionnaireType'] ?? 'EPDS',
      answers: answers,
      totalScore: json['totalScore'],
      riskLevel: json['riskLevel'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

/// Postpartum Checkup Model
class PostpartumCheckup {
  final String id;
  final String postpartumId;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final bool isCompleted;
  final bool? cleared;
  final String? notes;
  final DateTime createdAt;

  PostpartumCheckup({
    required this.id,
    required this.postpartumId,
    required this.scheduledDate,
    this.completedDate,
    this.isCompleted = false,
    this.cleared,
    this.notes,
    required this.createdAt,
  });

  /// Get days until checkup
  int get daysUntil {
    final now = DateTime.now();
    return scheduledDate.difference(now).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postpartumId': postpartumId,
      'scheduledDate': scheduledDate.toIso8601String(),
      'completedDate': completedDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'cleared': cleared,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PostpartumCheckup.fromJson(Map<String, dynamic> json) {
    return PostpartumCheckup(
      id: json['id'],
      postpartumId: json['postpartumId'],
      scheduledDate: DateTime.parse(json['scheduledDate']),
      completedDate: json['completedDate'] != null 
          ? DateTime.parse(json['completedDate']) 
          : null,
      isCompleted: json['isCompleted'] ?? false,
      cleared: json['cleared'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
