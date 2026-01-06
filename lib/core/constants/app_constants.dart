/// App Constants for Nurtivue
class AppConstants {
  // App Info
  static const String appName = 'Nurtivue';
  static const String appTagline = 'Your Complete Health Companion';
  static const String appVersion = '1.0.0';
  
  // Module Names
  static const String periodModule = 'Period Tracking';
  static const String pregnancyModule = 'Pregnancy';
  static const String postpartumModule = 'Postpartum';
  
  // Default Values
  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;
  static const int minCycleLength = 21;
  static const int maxCycleLength = 45;
  static const int minPeriodLength = 2;
  static const int maxPeriodLength = 10;
  
  // Pregnancy Constants
  static const int pregnancyWeeks = 40;
  static const int firstTrimesterEnd = 13;
  static const int secondTrimesterEnd = 27;
  
  // Postpartum Constants
  static const int acutePostpartumWeeks = 2;
  static const int earlyPostpartumWeeks = 6;
  static const int midPostpartumWeeks = 12;
  
  // Confidence Levels
  static const String confidenceLow = 'Low';
  static const String confidenceMedium = 'Medium';
  static const String confidenceHigh = 'High';
  
  // Flow Intensity
  static const List<String> flowIntensities = [
    'Light',
    'Medium',
    'Heavy',
    'Very Heavy',
  ];
  
  // Cervical Mucus Types
  static const List<String> mucusTypes = [
    'Dry',
    'Sticky',
    'Creamy',
    'Egg White',
    'Watery',
  ];
  
  // Common Symptoms
  static const List<String> periodSymptoms = [
    'Cramps',
    'Headache',
    'Bloating',
    'Fatigue',
    'Mood Swings',
    'Breast Tenderness',
    'Back Pain',
    'Nausea',
    'Insomnia',
    'Acne',
  ];
  
  // Mood Options
  static const List<String> moods = [
    'Happy',
    'Calm',
    'Neutral',
    'Stressed',
    'Sad',
    'Irritable',
    'Anxious',
    'Energetic',
  ];
  
  // Energy Levels
  static const List<String> energyLevels = [
    'Very Low',
    'Low',
    'Moderate',
    'High',
    'Very High',
  ];
  
  // Baby Size References (Pregnancy)
  static const Map<int, Map<String, String>> babySizeByWeek = {
    4: {'size': 'Poppy Seed', 'length': '0.04 in'},
    5: {'size': 'Sesame Seed', 'length': '0.05 in'},
    6: {'size': 'Lentil', 'length': '0.08 in'},
    7: {'size': 'Blueberry', 'length': '0.3 in'},
    8: {'size': 'Raspberry', 'length': '0.6 in'},
    9: {'size': 'Cherry', 'length': '0.9 in'},
    10: {'size': 'Strawberry', 'length': '1.2 in'},
    11: {'size': 'Lime', 'length': '1.6 in'},
    12: {'size': 'Plum', 'length': '2.1 in'},
    13: {'size': 'Peach', 'length': '2.9 in'},
    14: {'size': 'Lemon', 'length': '3.4 in'},
    15: {'size': 'Apple', 'length': '4.0 in'},
    16: {'size': 'Avocado', 'length': '4.6 in'},
    17: {'size': 'Pear', 'length': '5.1 in'},
    18: {'size': 'Bell Pepper', 'length': '5.6 in'},
    19: {'size': 'Mango', 'length': '6.0 in'},
    20: {'size': 'Banana', 'length': '6.5 in'},
    21: {'size': 'Carrot', 'length': '10.5 in'},
    22: {'size': 'Papaya', 'length': '10.9 in'},
    23: {'size': 'Grapefruit', 'length': '11.4 in'},
    24: {'size': 'Cantaloupe', 'length': '11.8 in'},
    25: {'size': 'Cauliflower', 'length': '13.6 in'},
    26: {'size': 'Lettuce', 'length': '14.0 in'},
    27: {'size': 'Cabbage', 'length': '14.4 in'},
    28: {'size': 'Eggplant', 'length': '14.8 in'},
    29: {'size': 'Butternut Squash', 'length': '15.2 in'},
    30: {'size': 'Cucumber', 'length': '15.7 in'},
    31: {'size': 'Coconut', 'length': '16.2 in'},
    32: {'size': 'Jicama', 'length': '16.7 in'},
    33: {'size': 'Pineapple', 'length': '17.2 in'},
    34: {'size': 'Cantaloupe', 'length': '17.7 in'},
    35: {'size': 'Honeydew Melon', 'length': '18.2 in'},
    36: {'size': 'Romaine Lettuce', 'length': '18.7 in'},
    37: {'size': 'Swiss Chard', 'length': '19.1 in'},
    38: {'size': 'Leek', 'length': '19.6 in'},
    39: {'size': 'Mini Watermelon', 'length': '20.0 in'},
    40: {'size': 'Watermelon', 'length': '20.2 in'},
  };
  
  // Trimester Names
  static const List<String> trimesters = [
    'First Trimester',
    'Second Trimester', 
    'Third Trimester',
  ];
  
  // Postpartum Weeks Description
  static const Map<String, String> postpartumPhases = {
    'acute': 'Acute Postpartum (Week 1-2)',
    'early': 'Early Postpartum (Week 3-6)',
    'mid': 'Mid Postpartum (Week 7-12)',
    'extended': 'Extended Postpartum (12+ Weeks)',
  };
  
  // Lochia Colors
  static const List<String> lochiaColors = [
    'Bright Red',
    'Pink',
    'Brown',
    'Yellow/White',
  ];
  
  // Feeding Types
  static const List<String> feedingTypes = [
    'Breastfeeding',
    'Bottle (Formula)',
    'Bottle (Pumped)',
    'Mixed',
  ];
  
  // Diaper Types
  static const List<String> diaperTypes = [
    'Wet Only',
    'Dirty Only',
    'Both',
  ];
  
  // Stool Colors (Baby)
  static const List<String> stoolColors = [
    'Black (Meconium)',
    'Dark Green',
    'Yellow',
    'Mustard Yellow',
    'Green',
    'Brown',
  ];
}

/// Enums for Type Safety
enum UserMode {
  period,
  pregnancy,
  postpartum,
}

enum FlowIntensity {
  spotting,
  light,
  medium,
  heavy,
  veryHeavy,
}

enum CervicalMucus {
  dry,
  sticky,
  creamy,
  eggWhite,
  watery,
}

enum Trimester {
  first,
  second,
  third,
}

enum PostpartumPhase {
  acute,
  early,
  mid,
  extended,
}

enum ConfidenceLevel {
  low,
  medium,
  high,
}

enum FeedingType {
  breastfeeding,
  bottleFormula,
  bottlePumped,
  mixed,
}
