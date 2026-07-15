import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/profile_session.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';
import '../widgets/profile_summary_card.dart';
import '../widgets/settings_section_card.dart';
import '../widgets/premium_settings_tile.dart';
import 'edit_profile_screen.dart';
import 'reminders_screen.dart';
import 'export_progress_screen.dart';
import 'language_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  final String selectedLanguage;
  const SettingsScreen({super.key, required this.selectedLanguage});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = false;
  bool _isCheckingPermissions = true;

  @override
  void initState() {
    super.initState();
    _checkNotificationStatus();
  }

  Future<void> _checkNotificationStatus() async {
    if (kIsWeb) {
      setState(() => _isCheckingPermissions = false);
      return;
    }
    final enabled = await NotificationService.instance.areNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _isCheckingPermissions = false;
    });
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryPurple, AppColors.primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.getText('title'),
                    style: AppTextStyles.h2.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.getText('about_desc'),
                    style: AppTextStyles.bodyM.copyWith(color: AppColors.darkNavy),
                  ),
                  const SizedBox(height: 24),
                  _buildAboutInfo(Icons.verified_rounded, '${AppLocalizations.getText('version')}: 1.0.0'),
                  _buildAboutInfo(Icons.code_rounded, AppLocalizations.getText('technologies')),
                  _buildAboutInfo(Icons.lock_rounded, AppLocalizations.getText('data_locally')),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(AppLocalizations.getText('cancel')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileSession.instance.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppLocalizations.getText('settings')),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (profile != null)
              ProfileSummaryCard(
                profile: profile,
                onEdit: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(selectedLanguage: widget.selectedLanguage),
                    ),
                  );
                  if (result == true) setState(() {});
                },
              ),
            
            _buildSectionTitle(AppLocalizations.getText('choose_language')),
            SettingsSectionCard(
              children: [
                PremiumSettingsTile(
                  icon: Icons.translate_rounded,
                  iconColor: AppColors.primaryPurple,
                  title: AppLocalizations.getText('language'),
                  subtitle: widget.selectedLanguage == 'en' ? 'English' : (widget.selectedLanguage == 'si' ? 'සිංහල' : 'தமிழ்'),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LanguageSelectionScreen(isSettings: true)),
                    );
                    setState(() {});
                  },
                ),
              ],
            ),

            _buildSectionTitle(AppLocalizations.getText('reminders')),
            SettingsSectionCard(
              children: [
                PremiumSettingsTile(
                  icon: Icons.notifications_none_rounded,
                  iconColor: AppColors.warning,
                  title: AppLocalizations.getText('active_reminders'),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RemindersScreen(selectedLanguage: widget.selectedLanguage),
                      ),
                    );
                    _checkNotificationStatus();
                  },
                ),
                if (!_isCheckingPermissions)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Row(
                      children: [
                        Icon(
                          _notificationsEnabled ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
                          size: 14,
                          color: _notificationsEnabled ? AppColors.success : AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _notificationsEnabled ? AppLocalizations.getText('status_enabled') : AppLocalizations.getText('status_disabled'),
                          style: AppTextStyles.caption.copyWith(
                            color: _notificationsEnabled ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            _buildSectionTitle(AppLocalizations.getText('data_reports')),
            SettingsSectionCard(
              children: [
                PremiumSettingsTile(
                  icon: Icons.ios_share_rounded,
                  iconColor: AppColors.primaryBlue,
                  title: AppLocalizations.getText('export_progress'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExportProgressScreen(selectedLanguage: widget.selectedLanguage),
                    ),
                  ),
                ),
              ],
            ),

            _buildSectionTitle(AppLocalizations.getText('application')),
            SettingsSectionCard(
              children: [
                PremiumSettingsTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.darkNavy,
                  title: AppLocalizations.getText('about'),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 24, 8),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          letterSpacing: 1.2,
          fontWeight: FontWeight.w900,
          color: AppColors.secondaryText,
        ),
      ),
    );
  }
}

