import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/job.dart';
import '../models/student_profile.dart';
import '../models/dashboard_stats.dart';
import '../database/job_database.dart';
import '../services/export_service.dart';
import '../services/profile_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import '../widgets/export_type_card.dart';
import '../widgets/premium_toggle_row.dart';

class ExportProgressScreen extends StatefulWidget {
  final String selectedLanguage;
  const ExportProgressScreen({super.key, required this.selectedLanguage});

  @override
  State<ExportProgressScreen> createState() => _ExportProgressScreenState();
}

class _ExportProgressScreenState extends State<ExportProgressScreen> {
  bool _isLoading = true;
  bool _isGenerating = false;

  List<Job> _allJobs = [];
  StudentProfile? _profile;
  DashboardStats _stats = DashboardStats.empty();

  String _selectedScope = 'All Jobs';
  bool _includeProfileDetails = true;
  bool _includeJobUrls = true;
  bool _includeNotes = false;
  bool _includeReminders = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    ExportService.instance.cleanupOldExports();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final jobs = await JobDatabase.instance.getJobs();
      final profile = ProfileSession.instance.profile;
      final stats = await JobDatabase.instance.getDashboardStats();

      if (!mounted) return;
      setState(() {
        _allJobs = jobs;
        _profile = profile;
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  List<Job> _getFilteredJobs() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextWeek = today.add(const Duration(days: 7));

    switch (_selectedScope) {
      case 'Saved':
      case 'Applied':
      case 'Interview':
      case 'Offer':
      case 'Rejected':
        return _allJobs.where((j) => j.status == _selectedScope).toList();
      case 'Upcoming Deadlines':
        return _allJobs.where((j) {
          if (j.deadline.isEmpty) return false;
          final dt = JobFilterUtils.parseDeadline(j.deadline);
          if (dt == null) return false;
          final deadlineDate = DateTime(dt.year, dt.month, dt.day);
          return !deadlineDate.isBefore(today) &&
              !deadlineDate.isAfter(nextWeek);
        }).toList();
      case 'Overdue Jobs':
        return _allJobs.where((j) {
          if (j.deadline.isEmpty) return false;
          final dt = JobFilterUtils.parseDeadline(j.deadline);
          if (dt == null) return false;
          final deadlineDate = DateTime(dt.year, dt.month, dt.day);
          return deadlineDate.isBefore(today);
        }).toList();
      case 'Reminders Enabled':
        return _allJobs.where((j) => j.reminderEnabled).toList();
      default:
        return _allJobs;
    }
  }

  Future<void> _exportCsv() async {
    final jobs = _getFilteredJobs();
    if (jobs.isEmpty) {
      _showSnack(AppLocalizations.getText('no_jobs_scope'));
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final result = await ExportService.instance.generateCsv(
        jobs: jobs,
        includeJobUrls: _includeJobUrls,
        includeNotes: _includeNotes,
        includeReminders: _includeReminders,
      );
      await ExportService.instance.shareFile(result);
      _showSnack(AppLocalizations.getText('export_completed'));
    } catch (e) {
      _showSnack(AppLocalizations.getText('gen_error'));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _generatePdf() async {
    final jobs = _getFilteredJobs();
    if (jobs.isEmpty) {
      _showSnack(AppLocalizations.getText('no_jobs_scope'));
      return;
    }

    if (_profile == null) {
      _showSnack('Profile data missing');
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final result = await ExportService.instance.generatePdf(
        jobs: jobs,
        profile: _profile!,
        stats: _stats,
        scopeLabel: _getScopeLocalizedLabel(_selectedScope),
        includeProfileDetails: _includeProfileDetails,
        includeJobUrls: _includeJobUrls,
        includeNotes: _includeNotes,
        includeReminders: _includeReminders,
      );
      await ExportService.instance.shareFile(result);
      _showSnack(AppLocalizations.getText('export_completed'));
    } catch (e) {
      _showSnack(AppLocalizations.getText('gen_error'));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _shareSummary() async {
    final summary = ExportService.instance.buildTextSummary(
      stats: _stats,
      title: 'UniJobs LK — Application Progress',
      totalLabel: 'Total Jobs',
      statusLabels: {
        'Saved': AppLocalizations.getText('saved'),
        'Applied': AppLocalizations.getText('applied'),
        'Interview': AppLocalizations.getText('interview'),
        'Offer': AppLocalizations.getText('offer'),
        'Rejected': AppLocalizations.getText('rejected'),
      },
      upcomingLabel: 'Upcoming Deadlines',
      generatedLabel: AppLocalizations.getText('generated_on'),
    );

    try {
      await ExportService.instance.shareTextSummary(summary);
    } catch (e) {
      await Clipboard.setData(ClipboardData(text: summary));
      _showSnack(AppLocalizations.getText('summary_copied'));
    }
  }

  String _getScopeLocalizedLabel(String scope) {
    switch (scope) {
      case 'All Jobs': return AppLocalizations.getText('all_jobs_scope');
      case 'Saved': return AppLocalizations.getText('saved');
      case 'Applied': return AppLocalizations.getText('applied');
      case 'Interview': return AppLocalizations.getText('interview');
      case 'Offer': return AppLocalizations.getText('offer');
      case 'Rejected': return AppLocalizations.getText('rejected');
      case 'Upcoming Deadlines': return AppLocalizations.getText('upcoming_scope');
      case 'Overdue Jobs': return AppLocalizations.getText('overdue_scope');
      case 'Reminders Enabled': return AppLocalizations.getText('reminders_scope');
      default: return scope;
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredJobs = _getFilteredJobs();
    final count = filteredJobs.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(AppLocalizations.getText('export_progress'))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.getText('export_subtitle'),
                    style: AppTextStyles.bodyM.copyWith(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 24),
                  _buildScopeFilter(),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      ExportTypeCard(
                        title: 'CSV',
                        description: 'Excel compatible',
                        icon: Icons.table_chart_rounded,
                        color: AppColors.success,
                        count: count,
                        isGenerating: _isGenerating,
                        loadingLabel: 'Saving...',
                        onTap: _exportCsv,
                      ),
                      const SizedBox(width: 16),
                      ExportTypeCard(
                        title: 'PDF',
                        description: 'Visual report',
                        icon: Icons.picture_as_pdf_rounded,
                        color: AppColors.error,
                        count: count,
                        isGenerating: _isGenerating,
                        loadingLabel: 'Generating...',
                        onTap: _generatePdf,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildPrivacySection(),
                  const SizedBox(height: 40),
                  _buildShareButton(),
                  const SizedBox(height: 40),
                  if (Theme.of(context).platform != TargetPlatform.android)
                    Center(
                      child: Text(
                        AppLocalizations.getText('web_export_msg'),
                        style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                      ),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildScopeFilter() {
    final scopes = ['All Jobs', 'Saved', 'Applied', 'Interview', 'Offer', 'Rejected', 'Upcoming Deadlines', 'Overdue Jobs', 'Reminders Enabled'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.getText('export_scope'), style: AppTextStyles.h3),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: scopes.map((s) {
              final isSelected = _selectedScope == s;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text(_getScopeLocalizedLabel(s)),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _selectedScope = s);
                  },
                  selectedColor: AppColors.primaryPurple,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.secondaryText,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: isSelected ? AppColors.primaryPurple : AppColors.border),
                  ),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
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
          Text(AppLocalizations.getText('privacy_controls'), style: AppTextStyles.h3),
          const SizedBox(height: 16),
          PremiumToggleRow(
            label: AppLocalizations.getText('inc_profile'),
            value: _includeProfileDetails,
            onChanged: (v) => setState(() => _includeProfileDetails = v),
            icon: Icons.person_outline_rounded,
          ),
          PremiumToggleRow(
            label: AppLocalizations.getText('inc_urls'),
            value: _includeJobUrls,
            onChanged: (v) => setState(() => _includeJobUrls = v),
            icon: Icons.link_rounded,
          ),
          PremiumToggleRow(
            label: AppLocalizations.getText('inc_notes'),
            value: _includeNotes,
            onChanged: (v) => setState(() => _includeNotes = v),
            icon: Icons.notes_rounded,
          ),
          PremiumToggleRow(
            label: AppLocalizations.getText('inc_reminders'),
            value: _includeReminders,
            onChanged: (v) => setState(() => _includeReminders = v),
            icon: Icons.notifications_none_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildShareButton() {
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
      child: ElevatedButton.icon(
        onPressed: _isGenerating ? null : _shareSummary,
        icon: const Icon(Icons.share_rounded, color: Colors.white),
        label: Text(AppLocalizations.getText('share_summary'), style: AppTextStyles.button),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}

