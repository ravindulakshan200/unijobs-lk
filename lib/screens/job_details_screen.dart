import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/job.dart';
import '../database/job_database.dart';
import '../utils/job_status.dart';
import '../services/profile_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import '../widgets/premium_job_summary_card.dart';
import '../widgets/job_detail_tabs.dart';
import '../widgets/premium_link_card.dart';
import '../widgets/premium_action_bar.dart';
import 'quick_save_job_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final Job job;
  final String selectedLanguage;

  const JobDetailsScreen({
    super.key,
    required this.job,
    required this.selectedLanguage,
  });

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  late String _currentStatus;
  late Job _currentJob;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentJob = widget.job;
    _currentStatus = _currentJob.status.isEmpty ? 'Saved' : _currentJob.status;
  }

  Future<void> _refreshJob() async {
    if (_currentJob.id == null) return;
    final updated = await JobDatabase.instance.getJobById(_currentJob.id!);
    if (updated != null && mounted) {
      setState(() {
        _currentJob = updated;
        _currentStatus = _currentJob.status.isEmpty
            ? 'Saved'
            : _currentJob.status;
      });
    }
  }

  List<String> getMatchedSkills(String jobSkills) {
    if (jobSkills.isEmpty || ProfileSession.instance.studentSkills.isEmpty) {
      return [];
    }

    final studentSet = ProfileSession.instance.studentSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final jobList = jobSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();

    return jobList.where((skill) => studentSet.contains(skill)).toList();
  }

  List<String> getMissingSkills(String jobSkills) {
    if (jobSkills.isEmpty) return [];
    if (ProfileSession.instance.studentSkills.isEmpty) {
      return jobSkills
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final studentSet = ProfileSession.instance.studentSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toSet();
    final jobList = jobSkills
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();

    return jobList.where((skill) => !studentSet.contains(skill)).toList();
  }

  Future<void> _updateStatus(String newStatus) async {
    final updatedJob = _currentJob.copyWith(status: newStatus);
    await JobDatabase.instance.updateJob(updatedJob);

    if (!mounted) return;
    setState(() {
      _currentJob = updatedJob;
      _currentStatus = newStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.getText('status_updated')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _launchURL(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    String link = _currentJob.jobLink.trim().replaceAll(RegExp(r'\s+'), '');

    if (link.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.getText('no_link')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!link.startsWith('http://') && !link.startsWith('https://')) {
      link = 'https://$link';
    }

    final uri = Uri.tryParse(link);
    if (uri == null || uri.host.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.getText('cant_open_link')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (!await launchUrl(uri, mode: LaunchMode.platformDefault)) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.getText('cant_open_link')),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.getText('cant_open_link')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showStatusPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.getText('change_status'),
                style: AppTextStyles.h2,
              ),
              const SizedBox(height: 24),
              ...JobStatus.all.map(
                (s) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    s == _currentStatus
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: s == _currentStatus
                        ? AppColors.primaryPurple
                        : AppColors.secondaryText,
                  ),
                  title: Text(
                    AppLocalizations.getText(s.toLowerCase()),
                    style: AppTextStyles.bodyL.copyWith(
                      fontWeight: s == _currentStatus
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _updateStatus(s);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteJob() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.getText('delete_title')),
        content: Text(AppLocalizations.getText('delete_message')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.getText('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              AppLocalizations.getText('delete'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await JobDatabase.instance.deleteJob(_currentJob.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.getText('delete_success'))),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppLocalizations.getText('job_details')),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.edit_rounded,
              color: AppColors.primaryPurple,
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuickSaveJobScreen(
                    selectedLanguage: widget.selectedLanguage,
                    existingJob: _currentJob,
                  ),
                ),
              );
              if (result == true) {
                await _refreshJob();
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: AppColors.darkNavy,
            ),
            onSelected: (val) {
              if (val == 'delete') _deleteJob();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(AppLocalizations.getText('delete')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  PremiumJobSummaryCard(
                    job: _currentJob,
                    skillMatchScore: JobFilterUtils.calculateSkillMatch(
                      _currentJob.requiredSkills,
                    ),
                  ),
                  JobDetailTabs(
                    selectedIndex: _selectedTabIndex,
                    onTabSelected: (index) =>
                        setState(() => _selectedTabIndex = index),
                    labels: [
                      AppLocalizations.getText('overview'),
                      AppLocalizations.getText('requirements'),
                      AppLocalizations.getText('notes_tab'),
                      AppLocalizations.getText('activity'),
                    ],
                  ),
                  _buildTabContent(),
                ],
              ),
            ),
          ),
          PremiumActionBar(
            primaryLabel: AppLocalizations.getText('apply_now'),
            onPrimaryPressed: () => _launchURL(context),
            secondaryLabel: _currentStatus == 'Saved'
                ? AppLocalizations.getText('mark_as_applied')
                : AppLocalizations.getText('change_status'),
            onSecondaryPressed: _showStatusPicker,
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildRequirementsTab();
      case 2:
        return _buildNotesTab();
      case 3:
        return _buildActivityTab();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildOverviewTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          PremiumLinkCard(
            url: _currentJob.jobLink,
            onOpen: () => _launchURL(context),
          ),
          const SizedBox(height: 20),
          _buildInfoRow(
            Icons.business_rounded,
            AppLocalizations.getText('company'),
            _currentJob.companyName,
          ),
          _buildInfoRow(
            Icons.location_on_rounded,
            AppLocalizations.getText('location'),
            _currentJob.location,
          ),
          _buildInfoRow(
            Icons.category_rounded,
            AppLocalizations.getText('category'),
            _currentJob.jobCategory,
          ),
          _buildInfoRow(
            Icons.event_available_rounded,
            AppLocalizations.getText('deadline'),
            _currentJob.deadline,
          ),
          _buildInfoRow(
            Icons.notifications_active_rounded,
            AppLocalizations.getText('reminder_status'),
            _currentJob.reminderEnabled
                ? AppLocalizations.getText('status_enabled')
                : AppLocalizations.getText('status_disabled'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildRequirementsTab() {
    final matched = getMatchedSkills(_currentJob.requiredSkills);
    final missing = getMissingSkills(_currentJob.requiredSkills);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(AppLocalizations.getText('skills')),
          const SizedBox(height: 12),
          Text(
            _currentJob.requiredSkills.isEmpty
                ? AppLocalizations.getText('no_skills')
                : _currentJob.requiredSkills,
            style: AppTextStyles.bodyM,
          ),
          if (matched.isNotEmpty || missing.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildSectionTitle(AppLocalizations.getText('skill_match')),
            const SizedBox(height: 16),
            if (matched.isNotEmpty) ...[
              Text(
                AppLocalizations.getText('matched_skills'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: matched
                    .map((s) => _buildSkillChip(s, AppColors.success))
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],
            if (missing.isNotEmpty) ...[
              Text(
                AppLocalizations.getText('missing_skills'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: missing
                    .map((s) => _buildSkillChip(s, AppColors.error))
                    .toList(),
              ),
            ],
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildNotesTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(AppLocalizations.getText('notes')),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _currentJob.notes.isEmpty
                  ? AppLocalizations.getText('no_notes')
                  : _currentJob.notes,
              style: AppTextStyles.bodyM,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildActivityTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(AppLocalizations.getText('activity')),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.info_outline_rounded,
            AppLocalizations.getText('current_status'),
            AppLocalizations.getText(_currentStatus.toLowerCase()),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.softLavender.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.history_rounded,
                  color: AppColors.secondaryText,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    "Detailed activity history is not yet available.",
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.secondaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.h3);
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.secondaryText),
          const SizedBox(width: 16),
          Text(
            label,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.secondaryText),
          ),
          const Spacer(),
          Text(
            value.isEmpty ? AppLocalizations.getText('not_specified') : value,
            style: AppTextStyles.bodyM.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
