import 'package:flutter/material.dart';
import '../models/job.dart';
import '../models/dashboard_stats.dart';
import '../database/job_database.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import '../widgets/tracker_status_summary.dart';
import '../widgets/premium_tracker_job_card.dart';
import '../widgets/empty_state_display.dart';
import 'job_details_screen.dart';
import 'quick_save_job_screen.dart';

class ApplicationTrackerScreen extends StatefulWidget {
  final String selectedLanguage;
  const ApplicationTrackerScreen({super.key, required this.selectedLanguage});

  @override
  State<ApplicationTrackerScreen> createState() =>
      _ApplicationTrackerScreenState();
}

class _ApplicationTrackerScreenState extends State<ApplicationTrackerScreen> {
  List<Job> _allJobs = [];
  List<Job> _filteredJobs = [];
  DashboardStats _stats = DashboardStats.empty();
  bool _isLoading = true;
  String _selectedStatus = 'All';
  String _sortBy = 'Recently Added';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final jobs = await JobDatabase.instance.getJobs();
      final stats = await JobDatabase.instance.getDashboardStats();
      if (!mounted) return;
      setState(() {
        _allJobs = jobs;
        _stats = stats;
        _isLoading = false;
        _applyFilters();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    var filtered = _allJobs.where((job) {
      final matchesStatus =
          _selectedStatus == 'All' || job.status == _selectedStatus;
      final matchesSearch =
          job.jobTitle.toLowerCase().contains(query) ||
          job.companyName.toLowerCase().contains(query) ||
          job.location.toLowerCase().contains(query) ||
          job.jobCategory.toLowerCase().contains(query) ||
          job.requiredSkills.toLowerCase().contains(query);
      return matchesStatus && matchesSearch;
    }).toList();

    // Sorting
    if (_sortBy == 'Recently Added') {
      filtered.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    } else if (_sortBy == 'Company A-Z') {
      filtered.sort(
        (a, b) =>
            a.companyName.toLowerCase().compareTo(b.companyName.toLowerCase()),
      );
    } else if (_sortBy == 'Highest Skill Match') {
      filtered.sort(
        (a, b) => JobFilterUtils.calculateSkillMatch(
          b.requiredSkills,
        ).compareTo(JobFilterUtils.calculateSkillMatch(a.requiredSkills)),
      );
    } else if (_sortBy == 'Deadline Closest') {
      filtered.sort((a, b) {
        final dateA = JobFilterUtils.parseDeadline(a.deadline);
        final dateB = JobFilterUtils.parseDeadline(b.deadline);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateA.compareTo(dateB);
      });
    }

    setState(() {
      _filteredJobs = filtered;
    });
  }

  Future<void> _updateStatus(Job job, String newStatus) async {
    if (job.status == newStatus) return;

    bool needsConfirmation =
        (job.status == 'Offer' && newStatus == 'Rejected') ||
        (job.status == 'Rejected' && newStatus == 'Offer');

    if (needsConfirmation) {
      bool? confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.getText('confirm_status_title')),
          content: Text(
            '${AppLocalizations.getText('confirm_status_msg')} ${AppLocalizations.getText(newStatus.toLowerCase())}?',
          ),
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
      if (!mounted || confirm != true) return;
    }

    try {
      final updatedJob = job.copyWith(status: newStatus);
      await JobDatabase.instance.updateJob(updatedJob);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.getText('status_updated')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.getText('status_update_error')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppLocalizations.getText('app_tracker')),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryPurple),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primaryPurple,
              child: Column(
                children: [
                  _buildHeaderActions(),
                  TrackerStatusSummary(
                    stats: _stats,
                    selectedStatus: _selectedStatus,
                    onStatusSelected: (status) {
                      setState(() => _selectedStatus = status);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _allJobs.isEmpty
                        ? EmptyStateDisplay(
                            status: _selectedStatus,
                            onAction: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => QuickSaveJobScreen(
                                    selectedLanguage: widget.selectedLanguage,
                                  ),
                                ),
                              );
                              _loadData();
                            },
                          )
                        : _filteredJobs.isEmpty
                        ? EmptyStateDisplay(
                            status: _selectedStatus,
                            isSearch: _searchController.text.isNotEmpty,
                            onAction: () {},
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: _filteredJobs.length,
                            itemBuilder: (context, index) {
                              final job = _filteredJobs[index];
                              return PremiumTrackerJobCard(
                                job: job,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => JobDetailsScreen(
                                        job: job,
                                        selectedLanguage:
                                            widget.selectedLanguage,
                                      ),
                                    ),
                                  );
                                  _loadData();
                                },
                                onStatusChange: (newStatus) =>
                                    _updateStatus(job, newStatus),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkNavy.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => _applyFilters(),
                decoration: InputDecoration(
                  hintText: AppLocalizations.getText('search_tracker_hint'),
                  hintStyle: AppTextStyles.bodyM.copyWith(
                    color: AppColors.secondaryText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.primaryPurple,
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkNavy.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              initialValue: _sortBy,
              icon: const Icon(
                Icons.sort_rounded,
                color: AppColors.primaryPurple,
              ),
              onSelected: (val) {
                setState(() => _sortBy = val);
                _applyFilters();
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'Recently Added',
                  child: Text(AppLocalizations.getText('recently_added')),
                ),
                PopupMenuItem(
                  value: 'Deadline Closest',
                  child: Text(AppLocalizations.getText('deadline_closest')),
                ),
                PopupMenuItem(
                  value: 'Company A-Z',
                  child: Text(AppLocalizations.getText('company_az')),
                ),
                PopupMenuItem(
                  value: 'Highest Skill Match',
                  child: Text(AppLocalizations.getText('highest_skill_match')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
