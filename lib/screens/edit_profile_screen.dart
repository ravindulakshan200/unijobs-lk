import 'package:flutter/material.dart';
import '../models/student_profile.dart';
import '../database/job_database.dart';
import '../services/profile_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';
import '../widgets/profile_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  final String selectedLanguage;
  const EditProfileScreen({super.key, required this.selectedLanguage});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  late TextEditingController _fullNameController;
  late TextEditingController _instituteController;
  late TextEditingController _courseController;
  late TextEditingController _academicYearController;
  late TextEditingController _skillsController;
  late TextEditingController _locationController;
  late TextEditingController _linkedinController;
  late TextEditingController _githubController;
  late TextEditingController _portfolioController;

  @override
  void initState() {
    super.initState();
    final profile = ProfileSession.instance.profile;
    _fullNameController = TextEditingController(text: profile?.fullName);
    _instituteController = TextEditingController(text: profile?.institute);
    _courseController = TextEditingController(text: profile?.course);
    _academicYearController = TextEditingController(text: profile?.academicYear);
    _skillsController = TextEditingController(text: profile?.skills);
    _locationController = TextEditingController(text: profile?.location);
    _linkedinController = TextEditingController(text: profile?.linkedin);
    _githubController = TextEditingController(text: profile?.github);
    _portfolioController = TextEditingController(text: profile?.portfolio);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _instituteController.dispose();
    _courseController.dispose();
    _academicYearController.dispose();
    _skillsController.dispose();
    _locationController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(AppLocalizations.getText('edit_profile'))),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Text(
                AppLocalizations.getText('profile_subtitle'),
                style: AppTextStyles.bodyM.copyWith(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormSection(
                      title: AppLocalizations.getText('personal_info'),
                      children: [
                        ProfileTextField(
                          label: AppLocalizations.getText('full_name'),
                          hintText: 'Enter your full name',
                          icon: Icons.person_rounded,
                          controller: _fullNameController,
                          validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.getText('req_full_name') : null,
                        ),
                        const SizedBox(height: 20),
                        ProfileTextField(
                          label: AppLocalizations.getText('institute'),
                          hintText: 'Enter your university name',
                          icon: Icons.school_rounded,
                          controller: _instituteController,
                          validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.getText('req_institute') : null,
                        ),
                        const SizedBox(height: 20),
                        ProfileTextField(
                          label: AppLocalizations.getText('course'),
                          hintText: 'e.g. BSc in Computer Science',
                          icon: Icons.book_rounded,
                          controller: _courseController,
                          validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.getText('req_course') : null,
                        ),
                        const SizedBox(height: 20),
                        ProfileTextField(
                          label: AppLocalizations.getText('academic_year'),
                          hintText: 'e.g. 2nd Year',
                          icon: Icons.calendar_today_rounded,
                          controller: _academicYearController,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildFormSection(
                      title: AppLocalizations.getText('pro_profile'),
                      children: [
                        ProfileTextField(
                          label: AppLocalizations.getText('skills'),
                          hintText: 'e.g. Flutter, Python, UI Design',
                          icon: Icons.psychology_rounded,
                          controller: _skillsController,
                          validator: (v) => v == null || v.trim().isEmpty ? AppLocalizations.getText('req_skills') : null,
                        ),
                        const SizedBox(height: 20),
                        ProfileTextField(
                          label: AppLocalizations.getText('location'),
                          hintText: 'e.g. Colombo, Sri Lanka',
                          icon: Icons.location_on_rounded,
                          controller: _locationController,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildFormSection(
                      title: AppLocalizations.getText('profile_links'),
                      children: [
                        ProfileTextField(
                          label: AppLocalizations.getText('linkedin'),
                          hintText: 'https://linkedin.com/in/username',
                          icon: Icons.link_rounded,
                          controller: _linkedinController,
                        ),
                        const SizedBox(height: 16),
                        ProfileTextField(
                          label: AppLocalizations.getText('github'),
                          hintText: 'https://github.com/username',
                          icon: Icons.code_rounded,
                          controller: _githubController,
                        ),
                        const SizedBox(height: 16),
                        ProfileTextField(
                          label: AppLocalizations.getText('portfolio'),
                          hintText: 'https://yourportfolio.com',
                          icon: Icons.language_rounded,
                          controller: _portfolioController,
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    _buildSaveButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryPurple, AppColors.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isSaving ? null : _saveProfile,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        child: Text(
          AppLocalizations.getText(_isSaving ? 'saving' : 'save_changes'),
          style: AppTextStyles.button,
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      try {
        final currentProfile = ProfileSession.instance.profile;
        final updatedProfile = StudentProfile(
          fullName: _fullNameController.text.trim(),
          institute: _instituteController.text.trim(),
          course: _courseController.text.trim(),
          academicYear: _academicYearController.text.trim(),
          skills: _skillsController.text.trim(),
          location: _locationController.text.trim(),
          linkedin: _linkedinController.text.trim(),
          github: _githubController.text.trim(),
          portfolio: _portfolioController.text.trim(),
          selectedLanguage: currentProfile?.selectedLanguage ?? 'en',
        );

        await JobDatabase.instance.saveProfile(updatedProfile);
        ProfileSession.instance.updateProfile(updatedProfile);

        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.getText('snack_profile_success')),
            behavior: SnackBarBehavior.floating,
          ),
        );
        navigator.pop(true);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

