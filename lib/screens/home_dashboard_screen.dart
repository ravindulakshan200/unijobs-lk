import 'package:flutter/material.dart';
import '../models/dashboard_stats.dart';
import '../models/job.dart';
import '../database/job_database.dart';
import '../services/profile_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/compact_job_card.dart';
import '../widgets/premium_card.dart';
import 'saved_jobs_screen.dart';
import 'quick_save_job_screen.dart';
import 'settings_screen.dart';
import 'application_tracker_screen.dart';
import 'export_progress_screen.dart';
import 'job_details_screen.dart';
import 'reminders_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  final String selectedLanguage;
  const HomeDashboardScreen({super.key, required this.selectedLanguage});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  DashboardStats _stats = DashboardStats.empty();
  List<Job> _upcomingJobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await JobDatabase.instance.getDashboardStats();
      final upcoming = await JobDatabase.instance.getUpcomingDeadlines(
        limit: 3,
      );
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _upcomingJobs = upcoming;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppLocalizations.getText('good_morning');
    if (hour < 17) return AppLocalizations.getText('good_afternoon');
    return AppLocalizations.getText('good_evening');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileSession.instance.profile;
    final name = profile?.fullName ?? 'Student';
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'S';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryPurple,
                ),
              )
            : RefreshIndicator(
                onRefresh: _refreshData,
                color: AppColors.primaryPurple,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      _buildTopBar(initials),
                      const SizedBox(height: 24),
                      _buildHeader(name),
                      const SizedBox(height: 24),
                      _buildStatsGrid(),
                      const SizedBox(height: 32),
                      _buildQuickActions(),
                      const SizedBox(height: 32),
                      _buildUpcomingDeadlines(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTopBar(String initials) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppLocalizations.getText('dashboard'), style: AppTextStyles.h2),
        Row(
          children: [
            IconButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SettingsScreen(
                      selectedLanguage: widget.selectedLanguage,
                    ),
                  ),
                );
                _refreshData();
              },
              icon: const Icon(Icons.settings_outlined, size: 24),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.primaryPurple,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getGreeting(),
          style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: AppTextStyles.h1.copyWith(fontSize: 24),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          AppLocalizations.getText('motivational_subtitle'),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.6,
      children: [
        DashboardStatCard(
          title: AppLocalizations.getText('saved'),
          value: '${_stats.savedCount}',
          icon: Icons.bookmark_rounded,
          accentColor: AppColors.primaryPurple,
          onTap: () => _navigateToJobs(initialStatus: 'Saved'),
        ),
        DashboardStatCard(
          title: AppLocalizations.getText('applied'),
          value: '${_stats.appliedCount}',
          icon: Icons.send_rounded,
          accentColor: AppColors.primaryBlue,
          onTap: () => _navigateToJobs(initialStatus: 'Applied'),
        ),
        DashboardStatCard(
          title: AppLocalizations.getText('interviews'),
          value: '${_stats.interviewCount}',
          icon: Icons.event_rounded,
          accentColor: AppColors.warning,
          onTap: () => _navigateToJobs(initialStatus: 'Interview'),
        ),
        DashboardStatCard(
          title: AppLocalizations.getText('offers'),
          value: '${_stats.offerCount}',
          icon: Icons.emoji_events_rounded,
          accentColor: AppColors.success,
          onTap: () => _navigateToJobs(initialStatus: 'Offer'),
        ),
      ],
    );
  }

  Widget _buildUpcomingDeadlines() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.getText('upcoming_deadlines'),
              style: AppTextStyles.h3,
            ),
            TextButton(
              onPressed: () => _navigateToJobs(filterUpcomingDeadlines: true),
              child: Text(
                AppLocalizations.getText('view_all'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_upcomingJobs.isEmpty)
          PremiumCard(
            padding: const EdgeInsets.symmetric(vertical: 24),
            borderRadius: 20,
            child: Center(
              child: Text(
                AppLocalizations.getText('no_upcoming_deadlines'),
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _upcomingJobs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final job = _upcomingJobs[index];
              return CompactJobCard(
                job: job,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => JobDetailsScreen(
                        job: job,
                        selectedLanguage: widget.selectedLanguage,
                      ),
                    ),
                  );
                  _refreshData();
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.getText('quick_save'), style: AppTextStyles.h3),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickActionItem(
              icon: Icons.add_rounded,
              label: AppLocalizations.getText('quick_save'),
              color: AppColors.primaryPurple,
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuickSaveJobScreen(
                      selectedLanguage: widget.selectedLanguage,
                    ),
                  ),
                );
                if (result == true) _refreshData();
              },
            ),
            _QuickActionItem(
              icon: Icons.analytics_outlined,
              label: AppLocalizations.getText('app_tracker'),
              color: AppColors.primaryBlue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ApplicationTrackerScreen(
                    selectedLanguage: widget.selectedLanguage,
                  ),
                ),
              ),
            ),
            _QuickActionItem(
              icon: Icons.notifications_none_rounded,
              label: AppLocalizations.getText('reminders'),
              color: AppColors.warning,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RemindersScreen(
                    selectedLanguage: widget.selectedLanguage,
                  ),
                ),
              ),
            ),
            _QuickActionItem(
              icon: Icons.ios_share_rounded,
              label: AppLocalizations.getText('export_progress'),
              color: AppColors.success,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExportProgressScreen(
                    selectedLanguage: widget.selectedLanguage,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _navigateToJobs({
    String? initialStatus,
    bool filterUpcomingDeadlines = false,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedJobsScreen(
          selectedLanguage: widget.selectedLanguage,
          initialStatus: initialStatus,
          filterUpcomingDeadlines: filterUpcomingDeadlines,
        ),
      ),
    );
    _refreshData();
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.darkNavy,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
