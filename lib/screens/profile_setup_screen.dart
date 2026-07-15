import 'package:flutter/material.dart';
import '../models/student_profile.dart';
import '../database/job_database.dart';
import '../services/profile_session.dart';
import '../utils/design_constants.dart';
import '../localization/app_localizations.dart';
import '../widgets/profile_text_field.dart';
import 'home_dashboard_screen.dart';

class StudentProfileSetupScreen extends StatefulWidget {
  final String selectedLanguage;
  const StudentProfileSetupScreen({super.key, required this.selectedLanguage});

  @override
  State<StudentProfileSetupScreen> createState() =>
      _StudentProfileSetupScreenState();
}

class _StudentProfileSetupScreenState extends State<StudentProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  final _fullNameController = TextEditingController();
  final _instituteController = TextEditingController();
  final _courseController = TextEditingController();
  final _academicYearController = TextEditingController();
  final _skillsController = TextEditingController();
  final _locationController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _portfolioController = TextEditingController();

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
      appBar: AppBar(title: Text(AppLocalizations.getText('student_profile'))),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.getText('profile_subtitle'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileTextField(
                      label: AppLocalizations.getText('full_name'),
                      hintText: 'Enter your full name',
                      icon: Icons.person_rounded,
                      controller: _fullNameController,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? AppLocalizations.getText('req_full_name')
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ProfileTextField(
                      label: AppLocalizations.getText('institute'),
                      hintText: 'Enter your university name',
                      icon: Icons.school_rounded,
                      controller: _instituteController,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? AppLocalizations.getText('req_institute')
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ProfileTextField(
                      label: AppLocalizations.getText('course'),
                      hintText: 'e.g. BSc in Computer Science',
                      icon: Icons.book_rounded,
                      controller: _courseController,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? AppLocalizations.getText('req_course')
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ProfileTextField(
                      label: AppLocalizations.getText('academic_year'),
                      hintText: 'e.g. 2nd Year',
                      icon: Icons.calendar_today_rounded,
                      controller: _academicYearController,
                    ),
                    const SizedBox(height: 20),
                    ProfileTextField(
                      label: AppLocalizations.getText('skills'),
                      hintText: 'e.g. Flutter, Python, UI Design',
                      icon: Icons.psychology_rounded,
                      controller: _skillsController,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? AppLocalizations.getText('req_skills')
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ProfileTextField(
                      label: AppLocalizations.getText('location'),
                      hintText: 'e.g. Colombo, Sri Lanka',
                      icon: Icons.location_on_rounded,
                      controller: _locationController,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      AppLocalizations.getText('profile_links'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (_formKey.currentState!.validate()) {
                                  setState(() => _isSaving = true);

                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  final navigator = Navigator.of(context);

                                  try {
                                    final profile = StudentProfile(
                                      fullName: _fullNameController.text.trim(),
                                      institute: _instituteController.text
                                          .trim(),
                                      course: _courseController.text.trim(),
                                      academicYear: _academicYearController.text
                                          .trim(),
                                      skills: _skillsController.text.trim(),
                                      location: _locationController.text.trim(),
                                      linkedin: _linkedinController.text.trim(),
                                      github: _githubController.text.trim(),
                                      portfolio: _portfolioController.text
                                          .trim(),
                                      selectedLanguage: widget.selectedLanguage,
                                    );

                                    await JobDatabase.instance.saveProfile(
                                      profile,
                                    );
                                    ProfileSession.instance.updateProfile(
                                      profile,
                                    );

                                    if (!mounted) return;

                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppLocalizations.getText(
                                            'snack_profile_success',
                                          ),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );

                                    navigator.pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            HomeDashboardScreen(
                                              selectedLanguage:
                                                  widget.selectedLanguage,
                                            ),
                                      ),
                                      (route) => false,
                                    );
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
                              },
                        child: Text(
                          _isSaving
                              ? AppLocalizations.getText('saving')
                              : AppLocalizations.getText('save_profile'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
