import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class SymptomsCard extends StatelessWidget {
  final Function(String) onSymptomTap;

  const SymptomsCard({
    super.key,
    required this.onSymptomTap,
  });

  @override
  Widget build(BuildContext context) {
    final symptoms = [
      _SymptomItem('Cramps', Icons.flash_on_rounded, AppColors.fireRed),
      _SymptomItem('Fatigue', Icons.battery_2_bar_rounded, AppColors.flameOrange),
      _SymptomItem('Headache', Icons.psychology_rounded, AppColors.sunsetOrange),
      _SymptomItem('Bloating', Icons.circle_outlined, AppColors.gold),
      _SymptomItem('Mood', Icons.mood_rounded, AppColors.royalBlue),
      _SymptomItem('Acne', Icons.face_rounded, AppColors.coral),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.flameOrange.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.fireGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.healing_rounded, color: AppColors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Quick Log Symptoms', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemCount: symptoms.length,
            itemBuilder: (context, index) {
              final symptom = symptoms[index];
              return GestureDetector(
                onTap: () => onSymptomTap(symptom.name),
                child: Container(
                  decoration: BoxDecoration(
                    color: symptom.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: symptom.color.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [symptom.color, symptom.color.withValues(alpha: 0.7)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: symptom.color.withValues(alpha: 0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(symptom.icon, color: AppColors.white, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        symptom.name,
                        style: AppTheme.labelSmall.copyWith(color: AppColors.white),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SymptomItem {
  final String name;
  final IconData icon;
  final Color color;

  _SymptomItem(this.name, this.icon, this.color);
}
