// lib/data/models/period_models.dart
import '../../core/constants/app_constants.dart';

/// Period Log Model
class PeriodLog {
  final String id;
  final DateTime periodStartDate;
  final DateTime? periodEndDate;
  final FlowIntensity flowIntensity;
  final bool spotting;
  final int? painLevel; // 0-5 scale
  final List<String> symptoms;
  final String? mood;
  final int? energyLevel; // 1-5 scale
  final CervicalMucus? cervicalMucus;
  final List<String> ovulationSigns;
  final bool? sexualActivity;
  final String? contraceptionUsed;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  PeriodLog({
    required this.id,
    required this.periodStartDate,
    this.periodEndDate,
    required this.flowIntensity,
    this.spotting = false,
    this.painLevel,
    this.symptoms = const [],
    this.mood,
    this.energyLevel,
    this.cervicalMucus,
    this.ovulationSigns = const [],
    this.sexualActivity,
    this.contraceptionUsed,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calculate period duration in days
  int get periodDuration {
    if (periodEndDate == null) return 1;
    return periodEndDate!.difference(periodStartDate).inDays + 1;
  }

  /// Check if period is still ongoing
  bool get isOngoing => periodEndDate == null;

  /// Copy with method for immutability
  PeriodLog copyWith({
    String? id,
    DateTime? periodStartDate,
    DateTime? periodEndDate,
    FlowIntensity? flowIntensity,
    bool? spotting,
    int? painLevel,
    List<String>? symptoms,
    String? mood,
    int? energyLevel,
    CervicalMucus? cervicalMucus,
    List<String>? ovulationSigns,
    bool? sexualActivity,
    String? contraceptionUsed,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PeriodLog(
      id: id ?? this.id,
      periodStartDate: periodStartDate ?? this.periodStartDate,
      periodEndDate: periodEndDate ?? this.periodEndDate,
      flowIntensity: flowIntensity ?? this.flowIntensity,
      spotting: spotting ?? this.spotting,
      painLevel: painLevel ?? this.painLevel,
      symptoms: symptoms ?? this.symptoms,
      mood: mood ?? this.mood,
      energyLevel: energyLevel ?? this.energyLevel,
      cervicalMucus: cervicalMucus ?? this.cervicalMucus,
      ovulationSigns: ovulationSigns ?? this.ovulationSigns,
      sexualActivity: sexualActivity ?? this.sexualActivity,
      contraceptionUsed: contraceptionUsed ?? this.contraceptionUsed,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'periodStartDate': periodStartDate.toIso8601String(),
      'periodEndDate': periodEndDate?.toIso8601String(),
      'flowIntensity': flowIntensity.index,
      'spotting': spotting,
      'painLevel': painLevel,
      'symptoms': symptoms,
      'mood': mood,
      'energyLevel': energyLevel,
      'cervicalMucus': cervicalMucus?.index,
      'ovulationSigns': ovulationSigns,
      'sexualActivity': sexualActivity,
      'contraceptionUsed': contraceptionUsed,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory PeriodLog.fromJson(Map<String, dynamic> json) {
    return PeriodLog(
      id: json['id'],
      periodStartDate: DateTime.parse(json['periodStartDate']),
      periodEndDate: json['periodEndDate'] != null 
          ? DateTime.parse(json['periodEndDate']) 
          : null,
      flowIntensity: FlowIntensity.values[json['flowIntensity']],
      spotting: json['spotting'] ?? false,
      painLevel: json['painLevel'],
      symptoms: List<String>.from(json['symptoms'] ?? []),
      mood: json['mood'],
      energyLevel: json['energyLevel'],
      cervicalMucus: json['cervicalMucus'] != null 
          ? CervicalMucus.values[json['cervicalMucus']] 
          : null,
      ovulationSigns: List<String>.from(json['ovulationSigns'] ?? []),
      sexualActivity: json['sexualActivity'],
      contraceptionUsed: json['contraceptionUsed'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PeriodLog && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Cycle Data Model (Derived from Period Logs)
class CycleData {
  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final int cycleLength;
  final int periodLength;
  final DateTime? estimatedOvulationDate;
  final DateTime? fertileWindowStart;
  final DateTime? fertileWindowEnd;
  final ConfidenceLevel confidenceLevel;
  final List<PeriodLog> periodLogs;

  CycleData({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.cycleLength,
    required this.periodLength,
    this.estimatedOvulationDate,
    this.fertileWindowStart,
    this.fertileWindowEnd,
    required this.confidenceLevel,
    this.periodLogs = const [],
  });

  /// Check if this cycle is complete
  bool get isComplete => endDate != null;

  /// Get fertile window as a list of dates
  List<DateTime> get fertileWindowDates {
    if (fertileWindowStart == null || fertileWindowEnd == null) return [];
    List<DateTime> dates = [];
    DateTime current = fertileWindowStart!;
    while (current.isBefore(fertileWindowEnd!) || current.isAtSameMomentAs(fertileWindowEnd!)) {
      dates.add(current);
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'cycleLength': cycleLength,
      'periodLength': periodLength,
      'estimatedOvulationDate': estimatedOvulationDate?.toIso8601String(),
      'fertileWindowStart': fertileWindowStart?.toIso8601String(),
      'fertileWindowEnd': fertileWindowEnd?.toIso8601String(),
      'confidenceLevel': confidenceLevel.index,
      'periodLogs': periodLogs.map((e) => e.toJson()).toList(),
    };
  }

  factory CycleData.fromJson(Map<String, dynamic> json) {
    return CycleData(
      id: json['id'],
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      cycleLength: json['cycleLength'],
      periodLength: json['periodLength'],
      estimatedOvulationDate: json['estimatedOvulationDate'] != null 
          ? DateTime.parse(json['estimatedOvulationDate']) 
          : null,
      fertileWindowStart: json['fertileWindowStart'] != null 
          ? DateTime.parse(json['fertileWindowStart']) 
          : null,
      fertileWindowEnd: json['fertileWindowEnd'] != null 
          ? DateTime.parse(json['fertileWindowEnd']) 
          : null,
      confidenceLevel: ConfidenceLevel.values[json['confidenceLevel']],
      periodLogs: (json['periodLogs'] as List?)
          ?.map((e) => PeriodLog.fromJson(e))
          .toList() ?? [],
    );
  }
}

/// Period Prediction Model
class PeriodPrediction {
  final DateTime expectedStartDate;
  final DateTime expectedEndDate;
  final int uncertaintyDays;
  final ConfidenceLevel confidenceLevel;
  final DateTime? fertileWindowStart;
  final DateTime? fertileWindowEnd;
  final DateTime? estimatedOvulationDate;
  final int? basedOnCycleCount;
  final double? averageCycleLength;

  PeriodPrediction({
    required this.expectedStartDate,
    required this.expectedEndDate,
    required this.uncertaintyDays,
    required this.confidenceLevel,
    this.fertileWindowStart,
    this.fertileWindowEnd,
    this.estimatedOvulationDate,
    this.basedOnCycleCount,
    this.averageCycleLength,
  });

  /// Get days until expected period
  int get daysUntilPeriod {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return expectedStartDate.difference(today).inDays;
  }

  /// Format expected date range as string
  String get dateRangeString {
    final start = expectedStartDate.subtract(Duration(days: uncertaintyDays));
    final end = expectedStartDate.add(Duration(days: uncertaintyDays));
    return '${_formatDate(start)} - ${_formatDate(end)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  Map<String, dynamic> toJson() {
    return {
      'expectedStartDate': expectedStartDate.toIso8601String(),
      'expectedEndDate': expectedEndDate.toIso8601String(),
      'uncertaintyDays': uncertaintyDays,
      'confidenceLevel': confidenceLevel.index,
      'fertileWindowStart': fertileWindowStart?.toIso8601String(),
      'fertileWindowEnd': fertileWindowEnd?.toIso8601String(),
      'estimatedOvulationDate': estimatedOvulationDate?.toIso8601String(),
    };
  }

  factory PeriodPrediction.fromJson(Map<String, dynamic> json) {
    return PeriodPrediction(
      expectedStartDate: DateTime.parse(json['expectedStartDate']),
      expectedEndDate: DateTime.parse(json['expectedEndDate']),
      uncertaintyDays: json['uncertaintyDays'],
      confidenceLevel: ConfidenceLevel.values[json['confidenceLevel']],
      fertileWindowStart: json['fertileWindowStart'] != null 
          ? DateTime.parse(json['fertileWindowStart']) 
          : null,
      fertileWindowEnd: json['fertileWindowEnd'] != null 
          ? DateTime.parse(json['fertileWindowEnd']) 
          : null,
      estimatedOvulationDate: json['estimatedOvulationDate'] != null 
          ? DateTime.parse(json['estimatedOvulationDate']) 
          : null,
    );
  }
}

/// Daily Log for quick symptom/mood tracking
class DailyLog {
  final String id;
  final DateTime date;
  final String? mood;
  final int? energyLevel;
  final FlowIntensity? flow;
  final List<String> symptoms;
  final CervicalMucus? cervicalMucus;
  final bool? sexualActivity;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyLog({
    required this.id,
    required this.date,
    this.mood,
    this.energyLevel,
    this.flow,
    this.symptoms = const [],
    this.cervicalMucus,
    this.sexualActivity,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mood': mood,
      'energyLevel': energyLevel,
      'flow': flow?.name,
      'symptoms': symptoms,
      'cervicalMucus': cervicalMucus?.index,
      'sexualActivity': sexualActivity,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      id: json['id'],
      date: DateTime.parse(json['date']),
      mood: json['mood'],
      energyLevel: json['energyLevel'],
      flow: json['flow'] != null ? FlowIntensity.values.firstWhere((f) => f.name == json['flow'], orElse: () => FlowIntensity.medium) : null,
      symptoms: List<String>.from(json['symptoms'] ?? []),
      cervicalMucus: json['cervicalMucus'] != null 
          ? CervicalMucus.values[json['cervicalMucus']] 
          : null,
      sexualActivity: json['sexualActivity'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
