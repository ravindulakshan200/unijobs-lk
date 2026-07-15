import 'package:flutter/material.dart';
import '../database/job_database.dart';
import '../services/profile_session.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';
import '../constants/app_constants.dart';
import '../widgets/language_option_card.dart';
import 'profile_setup_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  final bool isSettings;
  const LanguageSelectionScreen({super.key, this.isSettings = false});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = ProfileSession.instance.selectedLanguage;
  }

  Future<void> _handleLanguageSelect(String langCode) async {
    if (widget.isSettings) {
      if (langCode == _selectedLanguage) return;

      bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(AppLocalizations.getText('confirm_lang_title')),
          content: Text(AppLocalizations.getText('confirm_lang_msg')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.getText('cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.getText('confirm')),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      try {
        final profile = ProfileSession.instance.profile;
        if (profile != null) {
          final updatedProfile = profile.copyWith(selectedLanguage: langCode);
          await JobDatabase.instance.saveProfile(updatedProfile);
          ProfileSession.instance.updateProfile(updatedProfile);
          
          final jobs = await JobDatabase.instance.getJobs();
          await NotificationService.instance.rescheduleAllEnabledReminders(jobs, langCode);
          
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.getText('lang_changed')),
              behavior: SnackBarBehavior.floating,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to change language.')),
        );
      }
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => StudentProfileSetupScreen(selectedLanguage: langCode),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppLocalizations.getText('choose_language')),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.getText('select_preferred_language'),
                style: AppTextStyles.h1,
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.getText('change_later_settings'),
                style: AppTextStyles.bodyL.copyWith(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 48),
              LanguageOptionCard(
                title: AppLocalizations.getText('english'),
                subtitle: 'Use the app in English',
                icon: 'A',
                isSelected: _selectedLanguage == AppLanguages.en,
                onTap: () => _handleLanguageSelect(AppLanguages.en),
              ),
              LanguageOptionCard(
                title: AppLocalizations.getText('sinhala'),
                subtitle: 'App එක සිංහලෙන් භාවිතා කරන්න',
                icon: 'සි',
                isSelected: _selectedLanguage == AppLanguages.si,
                onTap: () => _handleLanguageSelect(AppLanguages.si),
              ),
              LanguageOptionCard(
                title: AppLocalizations.getText('tamil'),
                subtitle: 'தமிழில் app பயன்படுத்தவும்',
                icon: 'த',
                isSelected: _selectedLanguage == AppLanguages.ta,
                onTap: () => _handleLanguageSelect(AppLanguages.ta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

