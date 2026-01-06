import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/app_state_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Scaffold(
          backgroundColor: AppColors.richBlack,
          appBar: AppBar(
            title: Text('Settings', style: AppTheme.headlineMedium.copyWith(color: AppColors.white)),
            backgroundColor: AppColors.richBlack,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildModeSelector(context, appState),
                const SizedBox(height: 24),
                _buildSection('Cycle Settings', [
                  _buildSettingTile('Default Cycle Length', '${appState.userProfile?.defaultCycleLength ?? 28} days', Icons.loop_rounded, AppColors.fireRed),
                  _buildSettingTile('Default Period Length', '${appState.userProfile?.defaultPeriodLength ?? 5} days', Icons.water_drop_rounded, AppColors.flameOrange),
                ], AppColors.fireRed),
                const SizedBox(height: 16),
                _buildSection('Notifications', [
                  _buildSwitchTile(
                    'Enable Notifications', 
                    appState.userProfile?.notificationsEnabled ?? true, 
                    (v) => appState.updateNotificationSettings(v), 
                    AppColors.gold
                  ),
                  _buildSettingTile(
                    'Daily Log Reminder', 
                    'Get reminded to log data daily', 
                    Icons.notifications_active_rounded, 
                    AppColors.royalBlue,
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 20, minute: 0),
                      );
                      if (time != null) {
                        await NotificationService().scheduleDailyReminder(
                          id: 999,
                          title: 'How are you feeling today?',
                          body: 'Don\'t forget to log your symptoms and mood in Nurtivue.',
                          hour: time.hour,
                          minute: time.minute,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Daily reminder set for ${time.format(context)}'),
                              backgroundColor: AppColors.royalBlue,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ], AppColors.gold),
                const SizedBox(height: 16),
                _buildSection('Privacy & Data', [
                  _buildSettingTile('Export My Data', 'Download all your data', Icons.file_download_outlined, AppColors.royalBlue),
                  _buildSettingTile(
                    'Delete All Data', 
                    'Permanently remove data', 
                    Icons.delete_outline_rounded, 
                    AppColors.error, 
                    isDestructive: true,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppColors.cardDark,
                          title: Text('Delete All Data?', style: AppTheme.headlineSmall.copyWith(color: AppColors.white)),
                          content: Text('This action cannot be undone. All your history and reminders will be removed.', 
                              style: AppTheme.bodyMedium.copyWith(color: AppColors.gray400)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Cancel', style: TextStyle(color: AppColors.gray600)),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                await appState.deleteAllData();
                                await NotificationService().cancelAllNotifications();
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('All data deleted successfully'), backgroundColor: AppColors.error),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                              child: const Text('Delete Everything'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ], AppColors.royalBlue),
                const SizedBox(height: 16),
                _buildSection('About', [
                  _buildSettingTile('Version', '1.0.0', Icons.info_outline_rounded, AppColors.gold),
                  _buildSettingTile('Privacy Policy', '', Icons.privacy_tip_outlined, AppColors.gray400),
                  _buildSettingTile('Terms of Service', '', Icons.description_outlined, AppColors.gray400),
                ], AppColors.gray600),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeSelector(BuildContext context, AppStateProvider appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.goldGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.swap_horiz_rounded, color: AppColors.richBlack, size: 20),
              ),
              const SizedBox(width: 12),
              Text('Current Mode', style: AppTheme.titleMedium.copyWith(color: AppColors.white)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildModeChip('Period', UserMode.period, appState, AppColors.fireRed),
              const SizedBox(width: 10),
              _buildModeChip('Pregnancy', UserMode.pregnancy, appState, AppColors.royalBlue),
              const SizedBox(width: 10),
              _buildModeChip('Postpartum', UserMode.postpartum, appState, AppColors.gold),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(String label, UserMode mode, AppStateProvider appState, Color color) {
    final isSelected = appState.currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => appState.setCurrentMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: isSelected 
                ? LinearGradient(colors: [color, color.withValues(alpha: 0.8)])
                : null,
            color: isSelected ? null : AppColors.charcoal,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha: 0.3),
              width: isSelected ? 0 : 1,
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ] : null,
          ),
          child: Center(
            child: Text(label, style: AppTheme.labelMedium.copyWith(
              color: isSelected ? (color == AppColors.gold ? AppColors.richBlack : AppColors.white) : color,
              fontWeight: FontWeight.w600,
            )),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTheme.titleSmall.copyWith(color: accentColor)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accentColor.withValues(alpha: 0.2)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile(String title, String subtitle, IconData icon, Color iconColor, {bool isDestructive = false, VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: AppTheme.bodyMedium.copyWith(
          color: isDestructive ? AppColors.error : AppColors.white)),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: AppTheme.bodySmall.copyWith(color: AppColors.gray500)) : null,
      trailing: Icon(Icons.chevron_right_rounded, color: AppColors.gray600),
      onTap: onTap ?? () {},
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged, Color accentColor) {
    return SwitchListTile(
      title: Text(title, style: AppTheme.bodyMedium.copyWith(color: AppColors.white)),
      value: value,
      onChanged: onChanged,
      activeThumbColor: accentColor,
      activeTrackColor: accentColor.withValues(alpha: 0.4),
      inactiveThumbColor: AppColors.gray500,
      inactiveTrackColor: AppColors.gray700,
    );
  }
}
