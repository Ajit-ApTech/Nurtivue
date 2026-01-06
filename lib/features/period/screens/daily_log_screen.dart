import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../data/models/period_models.dart';

/// Enhanced Daily Log Screen - Clue-style circular tile interface
class DailyLogScreen extends StatefulWidget {
  final DateTime? selectedDate;
  
  const DailyLogScreen({super.key, this.selectedDate});

  @override
  State<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends State<DailyLogScreen> {
  final Uuid _uuid = const Uuid();
  late DateTime _selectedDate;
  
  // Flow & Period
  FlowIntensity? _selectedFlow;
  bool _spotting = false;
  
  // Symptoms
  final Set<String> _selectedSymptoms = {};
  
  // Mood & Energy
  String? _selectedMood;
  int _energyLevel = 3;
  
  // Sleep
  double _sleepHours = 7.0;
  String? _sleepQuality;
  
  // Exercise
  String? _exerciseType;
  int _exerciseDuration = 0;
  
  // Temperature (BBT)
  double? _temperature;
  
  // Cervical Mucus
  CervicalMucus? _cervicalMucus;
  
  // Skin & Hair
  final Set<String> _skinConditions = {};
  final Set<String> _hairConditions = {};
  
  // Digestion
  final Set<String> _digestionSymptoms = {};
  final Set<String> _cravings = {};
  
  // Sexual Activity
  bool? _sexualActivity;
  String? _contraceptionUsed;
  bool _protectedSex = false;
  bool _orgasm = false;
  
  // Menstrual Products
  String? _menstrualProduct;
  int _productChanges = 0;
  
  // Notes
  final TextEditingController _notesController = TextEditingController();
  
  // Category selection
  int _selectedCategoryIndex = 0;
  
  final List<_LogCategory> _categories = [
    _LogCategory('Flow', Icons.water_drop_rounded, AppColors.fireRed),
    _LogCategory('Mood', Icons.mood_rounded, AppColors.electricBlue),
    _LogCategory('Symptoms', Icons.healing_rounded, AppColors.flameOrange),
    _LogCategory('Sleep', Icons.bedtime_rounded, AppColors.deepBlue),
    _LogCategory('Exercise', Icons.fitness_center_rounded, AppColors.gold),
    _LogCategory('Temperature', Icons.thermostat_rounded, AppColors.sunsetOrange),
    _LogCategory('Cervical', Icons.opacity_rounded, AppColors.royalBlue),
    _LogCategory('Skin', Icons.face_rounded, AppColors.electricBlue),
    _LogCategory('Digestion', Icons.restaurant_rounded, AppColors.flameOrange),
    _LogCategory('Sex', Icons.favorite_rounded, AppColors.crimson),
    _LogCategory('Products', Icons.inventory_2_rounded, AppColors.gold),
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate ?? DateTime.now();
    _loadExistingLog();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingLog() async {
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final existingLog = appState.dailyLogs.where(
      (log) => _isSameDay(log.date, _selectedDate)
    ).firstOrNull;
    
    if (existingLog != null) {
      setState(() {
        _selectedFlow = existingLog.flow;
        _selectedSymptoms.addAll(existingLog.symptoms);
        _selectedMood = existingLog.mood;
        _energyLevel = existingLog.energyLevel ?? 3;
        _cervicalMucus = existingLog.cervicalMucus;
        _sexualActivity = existingLog.sexualActivity;
        _notesController.text = existingLog.notes ?? '';
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _saveLog() async {
    HapticFeedback.mediumImpact();
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    
    final log = DailyLog(
      id: _uuid.v4(),
      date: _selectedDate,
      mood: _selectedMood,
      energyLevel: _energyLevel,
      flow: _selectedFlow,
      symptoms: _selectedSymptoms.toList(),
      cervicalMucus: _cervicalMucus,
      sexualActivity: _sexualActivity,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    await appState.addDailyLog(log);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Daily log saved for ${DateFormat('MMM d').format(_selectedDate)}'),
          backgroundColor: AppColors.gold,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _previousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _loadExistingLog();
  }

  void _nextDay() {
    if (_selectedDate.isBefore(DateTime.now())) {
      setState(() {
        _selectedDate = _selectedDate.add(const Duration(days: 1));
      });
      _loadExistingLog();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.richBlack,
      appBar: AppBar(
        title: Text('Daily Log', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
        backgroundColor: AppColors.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _saveLog,
            child: Text('Save', style: AppTheme.titleMedium.copyWith(color: AppColors.gold)),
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
              _categories[_selectedCategoryIndex].color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            // Date Selector
            _buildDateSelector(),
            
            // Category Tabs
            _buildCategoryTabs(),
            
            // Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildCategoryContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    final isToday = _isSameDay(_selectedDate, DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left_rounded, color: AppColors.white, size: 28),
            onPressed: _previousDay,
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: AppColors.gold,
                        surface: AppColors.cardDark,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
                _loadExistingLog();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_rounded, color: AppColors.gold, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    isToday ? 'Today' : DateFormat('EEE, MMM d').format(_selectedDate),
                    style: AppTheme.titleMedium.copyWith(color: AppColors.white),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.chevron_right_rounded, 
              color: isToday ? AppColors.gray700 : AppColors.white, 
              size: 28
            ),
            onPressed: isToday ? null : _nextDay,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = index == _selectedCategoryIndex;
          
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedCategoryIndex = index);
            },
            child: Container(
              width: 70,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: isSelected 
                          ? LinearGradient(colors: [category.color, category.color.withValues(alpha: 0.8)])
                          : null,
                      color: isSelected ? null : AppColors.cardDark,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? category.color : category.color.withValues(alpha: 0.3),
                        width: isSelected ? 0 : 1,
                      ),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: category.color.withValues(alpha: 0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ] : null,
                    ),
                    child: Icon(
                      category.icon,
                      color: isSelected ? AppColors.white : category.color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.name,
                    style: AppTheme.labelSmall.copyWith(
                      color: isSelected ? category.color : AppColors.gray500,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryContent() {
    switch (_selectedCategoryIndex) {
      case 0:
        return _buildFlowSection();
      case 1:
        return _buildMoodSection();
      case 2:
        return _buildSymptomsSection();
      case 3:
        return _buildSleepSection();
      case 4:
        return _buildExerciseSection();
      case 5:
        return _buildTemperatureSection();
      case 6:
        return _buildCervicalSection();
      case 7:
        return _buildSkinHairSection();
      case 8:
        return _buildDigestionSection();
      case 9:
        return _buildSexSection();
      case 10:
        return _buildProductsSection();
      default:
        return _buildFlowSection();
    }
  }

  Widget _buildFlowSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Period Flow', Icons.water_drop_rounded, AppColors.fireRed),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: FlowIntensity.values.map((flow) {
            final isSelected = _selectedFlow == flow;
            return _buildFlowChip(flow, isSelected);
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Spotting', Icons.blur_circular_rounded, AppColors.flameOrange),
        const SizedBox(height: 12),
        _buildToggleOption('Spotting', _spotting, (v) => setState(() => _spotting = v)),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildFlowChip(FlowIntensity flow, bool isSelected) {
    final labels = ['Light', 'Medium', 'Heavy', 'Very Heavy'];
    final colors = [AppColors.flameOrange.withValues(alpha: 0.5), AppColors.flameOrange, AppColors.fireRed, AppColors.crimson];
    final index = flow.index;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedFlow = isSelected ? null : flow);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(colors: [colors[index], colors[index].withValues(alpha: 0.8)])
              : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? colors[index] : colors[index].withValues(alpha: 0.3),
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: colors[index].withValues(alpha: 0.4),
              blurRadius: 15,
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.water_drop_rounded, 
              color: isSelected ? AppColors.white : colors[index],
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              labels[index],
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodSection() {
    final moods = [
      _MoodOption('Happy', '😊', AppColors.gold),
      _MoodOption('Calm', '😌', AppColors.electricBlue),
      _MoodOption('Neutral', '😐', AppColors.gray500),
      _MoodOption('Sad', '😢', AppColors.deepBlue),
      _MoodOption('Anxious', '😰', AppColors.sunsetOrange),
      _MoodOption('Stressed', '😫', AppColors.flameOrange),
      _MoodOption('Irritable', '😤', AppColors.fireRed),
      _MoodOption('Energetic', '⚡', AppColors.gold),
      _MoodOption('Sensitive', '🥺', AppColors.royalBlue),
      _MoodOption('Confident', '💪', AppColors.electricBlue),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('How are you feeling?', Icons.mood_rounded, AppColors.electricBlue),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: moods.map((mood) {
            final isSelected = _selectedMood == mood.label;
            return _buildMoodChip(mood, isSelected);
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Energy Level', Icons.bolt_rounded, AppColors.gold),
        const SizedBox(height: 12),
        _buildEnergySlider(),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildMoodChip(_MoodOption mood, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedMood = isSelected ? null : mood.label);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(colors: [mood.color, mood.color.withValues(alpha: 0.8)])
              : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? mood.color : mood.color.withValues(alpha: 0.3),
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: mood.color.withValues(alpha: 0.4),
              blurRadius: 15,
            ),
          ] : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mood.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              mood.label,
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnergySlider() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('🔋 Low', style: AppTheme.bodySmall.copyWith(color: AppColors.gray500)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$_energyLevel/5', style: AppTheme.titleMedium.copyWith(color: AppColors.gold)),
            ),
            Text('High ⚡', style: AppTheme.bodySmall.copyWith(color: AppColors.gray500)),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppColors.gold,
            inactiveTrackColor: AppColors.gold.withValues(alpha: 0.2),
            thumbColor: AppColors.gold,
            overlayColor: AppColors.gold.withValues(alpha: 0.2),
            trackHeight: 8,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
          ),
          child: Slider(
            value: _energyLevel.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) => setState(() => _energyLevel = v.round()),
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomsSection() {
    final symptoms = [
      'Cramps', 'Headache', 'Bloating', 'Fatigue', 'Back Pain',
      'Breast Tenderness', 'Nausea', 'Acne', 'Insomnia', 'Hot Flashes',
      'Dizziness', 'Joint Pain', 'Migraine', 'Abdominal Pain', 'Leg Cramps',
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Physical Symptoms', Icons.healing_rounded, AppColors.flameOrange),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: symptoms.map((symptom) {
            final isSelected = _selectedSymptoms.contains(symptom);
            return _buildSymptomChip(symptom, isSelected);
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildSymptomChip(String symptom, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          if (isSelected) {
            _selectedSymptoms.remove(symptom);
          } else {
            _selectedSymptoms.add(symptom);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
        child: Text(
          symptom,
          style: AppTheme.labelMedium.copyWith(
            color: isSelected ? AppColors.white : AppColors.gray400,
          ),
        ),
      ),
    );
  }

  Widget _buildSleepSection() {
    final qualities = ['Terrible', 'Poor', 'Fair', 'Good', 'Great'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Hours of Sleep', Icons.bedtime_rounded, AppColors.deepBlue),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.deepBlue.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                '${_sleepHours.toStringAsFixed(1)} hours',
                style: AppTheme.displayMedium.copyWith(color: AppColors.deepBlue),
              ),
              const SizedBox(height: 16),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.deepBlue,
                  inactiveTrackColor: AppColors.deepBlue.withValues(alpha: 0.2),
                  thumbColor: AppColors.deepBlue,
                  overlayColor: AppColors.deepBlue.withValues(alpha: 0.2),
                  trackHeight: 8,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                ),
                child: Slider(
                  value: _sleepHours,
                  min: 0,
                  max: 12,
                  divisions: 24,
                  onChanged: (v) => setState(() => _sleepHours = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Sleep Quality', Icons.star_rounded, AppColors.gold),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: qualities.map((quality) {
            final isSelected = _sleepQuality == quality;
            return _buildOptionChip(quality, isSelected, AppColors.deepBlue, () {
              setState(() => _sleepQuality = isSelected ? null : quality);
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildExerciseSection() {
    final exercises = ['Walking', 'Running', 'Yoga', 'Gym', 'Swimming', 'Cycling', 'Dancing', 'HIIT', 'Pilates', 'Sports'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Exercise Type', Icons.fitness_center_rounded, AppColors.gold),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: exercises.map((exercise) {
            final isSelected = _exerciseType == exercise;
            return _buildOptionChip(exercise, isSelected, AppColors.gold, () {
              setState(() => _exerciseType = isSelected ? null : exercise);
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Duration (minutes)', Icons.timer_rounded, AppColors.gold),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                '$_exerciseDuration min',
                style: AppTheme.displayMedium.copyWith(color: AppColors.gold),
              ),
              const SizedBox(height: 16),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: AppColors.gold,
                  inactiveTrackColor: AppColors.gold.withValues(alpha: 0.2),
                  thumbColor: AppColors.gold,
                  overlayColor: AppColors.gold.withValues(alpha: 0.2),
                  trackHeight: 8,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                ),
                child: Slider(
                  value: _exerciseDuration.toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 36,
                  onChanged: (v) => setState(() => _exerciseDuration = v.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildTemperatureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Basal Body Temperature (BBT)', Icons.thermostat_rounded, AppColors.sunsetOrange),
        const SizedBox(height: 8),
        Text(
          'For accurate readings, measure before getting out of bed.',
          style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.sunsetOrange.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                _temperature != null ? '${_temperature!.toStringAsFixed(1)}°F' : 'Tap to enter',
                style: AppTheme.displayMedium.copyWith(
                  color: _temperature != null ? AppColors.sunsetOrange : AppColors.gray500,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (_temperature == null) {
                          _temperature = 97.0;
                        } else if (_temperature! > 96.0) {
                          _temperature = _temperature! - 0.1;
                        }
                      });
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.sunsetOrange.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.remove, color: AppColors.sunsetOrange),
                    ),
                  ),
                  const SizedBox(width: 40),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (_temperature == null) {
                          _temperature = 97.0;
                        } else if (_temperature! < 100.0) {
                          _temperature = _temperature! + 0.1;
                        }
                      });
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.sunsetOrange.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add, color: AppColors.sunsetOrange),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildCervicalSection() {
    final mucusTypes = [
      _MucusOption('Dry', 'No discharge', AppColors.gray500),
      _MucusOption('Sticky', 'Thick, tacky', AppColors.flameOrange),
      _MucusOption('Creamy', 'Like lotion', AppColors.electricBlue),
      _MucusOption('Egg White', 'Clear, stretchy', AppColors.gold),
      _MucusOption('Watery', 'Thin, wet', AppColors.royalBlue),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Cervical Mucus', Icons.opacity_rounded, AppColors.royalBlue),
        const SizedBox(height: 8),
        Text(
          'Track changes in cervical fluid to predict fertility.',
          style: AppTheme.bodySmall.copyWith(color: AppColors.gray500),
        ),
        const SizedBox(height: 16),
        ...mucusTypes.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          final isSelected = _cervicalMucus == CervicalMucus.values[index];
          
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _cervicalMucus = isSelected ? null : CervicalMucus.values[index]);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: isSelected 
                    ? LinearGradient(colors: [option.color, option.color.withValues(alpha: 0.8)])
                    : null,
                color: isSelected ? null : AppColors.cardDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? option.color : option.color.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: isSelected ? AppColors.white : AppColors.gray600,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.name,
                          style: AppTheme.titleSmall.copyWith(
                            color: isSelected ? AppColors.white : AppColors.gray300,
                          ),
                        ),
                        Text(
                          option.description,
                          style: AppTheme.bodySmall.copyWith(
                            color: isSelected ? AppColors.white.withValues(alpha: 0.8) : AppColors.gray500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildSkinHairSection() {
    final skinConditions = ['Clear', 'Oily', 'Dry', 'Acne', 'Breakout', 'Glowing', 'Dull'];
    final hairConditions = ['Normal', 'Oily', 'Dry', 'Shiny', 'Dull', 'Hair Loss', 'Good Hair Day'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Skin', Icons.face_rounded, AppColors.electricBlue),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: skinConditions.map((condition) {
            final isSelected = _skinConditions.contains(condition);
            return _buildMultiSelectChip(condition, isSelected, AppColors.electricBlue, () {
              setState(() {
                if (isSelected) {
                  _skinConditions.remove(condition);
                } else {
                  _skinConditions.add(condition);
                }
              });
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Hair', Icons.auto_awesome_rounded, AppColors.gold),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: hairConditions.map((condition) {
            final isSelected = _hairConditions.contains(condition);
            return _buildMultiSelectChip(condition, isSelected, AppColors.gold, () {
              setState(() {
                if (isSelected) {
                  _hairConditions.remove(condition);
                } else {
                  _hairConditions.add(condition);
                }
              });
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildDigestionSection() {
    final digestionSymptoms = ['Normal', 'Bloating', 'Constipation', 'Diarrhea', 'Gas', 'Nausea', 'Heartburn', 'Stomach Ache'];
    final cravings = ['Sweet', 'Salty', 'Spicy', 'Chocolate', 'Carbs', 'Caffeine', 'Junk Food', 'No Appetite'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Digestion', Icons.restaurant_rounded, AppColors.flameOrange),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: digestionSymptoms.map((symptom) {
            final isSelected = _digestionSymptoms.contains(symptom);
            return _buildMultiSelectChip(symptom, isSelected, AppColors.flameOrange, () {
              setState(() {
                if (isSelected) {
                  _digestionSymptoms.remove(symptom);
                } else {
                  _digestionSymptoms.add(symptom);
                }
              });
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Cravings', Icons.cake_rounded, AppColors.gold),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: cravings.map((craving) {
            final isSelected = _cravings.contains(craving);
            return _buildMultiSelectChip(craving, isSelected, AppColors.gold, () {
              setState(() {
                if (isSelected) {
                  _cravings.remove(craving);
                } else {
                  _cravings.add(craving);
                }
              });
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildSexSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Sexual Activity', Icons.favorite_rounded, AppColors.crimson),
        const SizedBox(height: 16),
        _buildToggleOption('Had Sex', _sexualActivity ?? false, (v) {
          setState(() => _sexualActivity = v);
        }),
        if (_sexualActivity == true) ...[
          const SizedBox(height: 16),
          _buildToggleOption('Protected', _protectedSex, (v) {
            setState(() => _protectedSex = v);
          }),
          const SizedBox(height: 16),
          _buildToggleOption('Orgasm', _orgasm, (v) {
            setState(() => _orgasm = v);
          }),
          const SizedBox(height: 24),
          _buildSectionTitle('Contraception Used', Icons.safety_check_rounded, AppColors.royalBlue),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: ['None', 'Condom', 'Pill', 'IUD', 'Implant', 'Ring', 'Patch', 'Withdrawal', 'FAM'].map((method) {
              final isSelected = _contraceptionUsed == method;
              return _buildOptionChip(method, isSelected, AppColors.royalBlue, () {
                setState(() => _contraceptionUsed = isSelected ? null : method);
              });
            }).toList(),
          ),
        ],
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  Widget _buildProductsSection() {
    final products = ['Pad', 'Tampon', 'Cup', 'Disc', 'Period Underwear', 'Liner', 'None'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Menstrual Product', Icons.inventory_2_rounded, AppColors.gold),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: products.map((product) {
            final isSelected = _menstrualProduct == product;
            return _buildOptionChip(product, isSelected, AppColors.gold, () {
              setState(() => _menstrualProduct = isSelected ? null : product);
            });
          }).toList(),
        ),
        const SizedBox(height: 24),
        _buildSectionTitle('Product Changes Today', Icons.swap_horiz_rounded, AppColors.flameOrange),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  if (_productChanges > 0) {
                    setState(() => _productChanges--);
                  }
                },
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove, color: AppColors.gold),
                ),
              ),
              const SizedBox(width: 24),
              Text(
                '$_productChanges',
                style: AppTheme.displayMedium.copyWith(color: AppColors.gold),
              ),
              const SizedBox(width: 24),
              IconButton(
                onPressed: () {
                  setState(() => _productChanges++);
                },
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, color: AppColors.gold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildNotesField(),
      ],
    );
  }

  // Helper Widgets
  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Text(title, style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
      ],
    );
  }

  Widget _buildToggleOption(String label, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: value ? AppColors.gold : AppColors.gray700),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.gold,
            activeTrackColor: AppColors.gold.withValues(alpha: 0.4),
            inactiveThumbColor: AppColors.gray500,
            inactiveTrackColor: AppColors.gray700,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionChip(String label, bool isSelected, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)])
              : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.labelMedium.copyWith(
            color: isSelected ? AppColors.white : AppColors.gray400,
          ),
        ),
      ),
    );
  }

  Widget _buildMultiSelectChip(String label, bool isSelected, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)])
              : null,
          color: isSelected ? null : AppColors.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(Icons.check, color: AppColors.white, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(
                color: isSelected ? AppColors.white : AppColors.gray400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Notes', Icons.edit_note_rounded, AppColors.gray500),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gray700),
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 3,
            style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
            decoration: InputDecoration(
              hintText: 'Add any notes...',
              hintStyle: AppTheme.bodyMedium.copyWith(color: AppColors.gray600),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }
}

// Helper Classes
class _LogCategory {
  final String name;
  final IconData icon;
  final Color color;
  
  _LogCategory(this.name, this.icon, this.color);
}

class _MoodOption {
  final String label;
  final String emoji;
  final Color color;
  
  _MoodOption(this.label, this.emoji, this.color);
}

class _MucusOption {
  final String name;
  final String description;
  final Color color;
  
  _MucusOption(this.name, this.description, this.color);
}
