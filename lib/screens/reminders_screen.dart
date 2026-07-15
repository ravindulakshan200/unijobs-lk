import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/job.dart';
import '../database/job_database.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import '../widgets/notification_status_card.dart';
import '../widgets/reminder_job_card.dart';
import 'job_details_screen.dart';

class RemindersScreen extends StatefulWidget {
  final String selectedLanguage;
  const RemindersScreen({super.key, required this.selectedLanguage});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  List<Job> _jobsWithReminders = [];
  List<Job> _overdueJobs = [];
  List<Job> _disabledReminders = [];
  List<Job> _filteredJobs = [];
  bool _isLoading = true;
  bool _notificationsEnabled = false;
  List<PendingNotificationRequest> _pendingNotifications = [];
  String _selectedFilter = 'Upcoming';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final jobs = await JobDatabase.instance.getJobs();
      final enabled = await NotificationService.instance.areNotificationsEnabled();
      final pending = await NotificationService.instance.getPendingNotifications();

      if (!mounted) return;

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      List<Job> upcoming = [];
      List<Job> overdue = [];
      List<Job> disabled = [];

      for (var job in jobs) {
        if (job.deadline.isEmpty) continue;
        final dt = JobFilterUtils.parseDeadline(job.deadline);
        if (dt == null) continue;
        final deadlineDate = DateTime(dt.year, dt.month, dt.day);

        if (deadlineDate.isBefore(today)) {
          overdue.add(job);
        } else if (job.reminderEnabled) {
          upcoming.add(job);
        } else {
          disabled.add(job);
        }
      }

      upcoming.sort((a, b) {
        final dA = JobFilterUtils.parseDeadline(a.deadline)!;
        final dB = JobFilterUtils.parseDeadline(b.deadline)!;
        return dA.compareTo(dB);
      });

      setState(() {
        _jobsWithReminders = upcoming;
        _overdueJobs = overdue;
        _disabledReminders = disabled;
        _notificationsEnabled = enabled;
        _pendingNotifications = pending;
        _isLoading = false;
        _applyFilter();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    switch (_selectedFilter) {
      case 'Upcoming':
        _filteredJobs = _jobsWithReminders;
        break;
      case 'Overdue':
        _filteredJobs = _overdueJobs;
        break;
      case 'Disabled':
        _filteredJobs = _disabledReminders;
        break;
      default:
        _filteredJobs = [..._jobsWithReminders, ..._disabledReminders];
        _filteredJobs.sort((a, b) {
          final dA = JobFilterUtils.parseDeadline(a.deadline);
          final dB = JobFilterUtils.parseDeadline(b.deadline);
          if (dA == null || dB == null) return 0;
          return dA.compareTo(dB);
        });
    }
  }

  Future<void> _toggleReminder(Job job) async {
    final updated = job.copyWith(reminderEnabled: !job.reminderEnabled);
    await JobDatabase.instance.updateJob(updated);

    if (updated.reminderEnabled) {
      await NotificationService.instance.scheduleJobReminders(
        updated,
        widget.selectedLanguage,
      );
    } else {
      await NotificationService.instance.cancelJobReminders(updated.id!);
    }

    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(AppLocalizations.getText('reminders')),
        centerTitle: false,
      ),
      body: kIsWeb
          ? Center(
              child: Text(
                AppLocalizations.getText('web_message'),
                style: AppTextStyles.bodyM.copyWith(color: AppColors.secondaryText),
              ),
            )
          : _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  color: AppColors.primaryPurple,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    children: [
                      NotificationStatusCard(
                        isEnabled: _notificationsEnabled,
                        onEnable: () async {
                          await NotificationService.instance.requestNotificationPermission();
                          _loadData();
                        },
                        onTest: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            await NotificationService.instance.showTestNotification(widget.selectedLanguage);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(AppLocalizations.getText('test_sent')),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } catch (e) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(AppLocalizations.getText('test_error')),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      _buildFilters(),
                      const SizedBox(height: 16),
                      if (_filteredJobs.isEmpty)
                        _buildEmptyState()
                      else
                        ..._filteredJobs.map((job) {
                          final isOverdue = _overdueJobs.contains(job);
                          final pendingCount = _pendingNotifications
                              .where((n) => n.id ~/ 10 == job.id)
                              .length;
                          return ReminderJobCard(
                            job: job,
                            isOverdue: isOverdue,
                            pendingCount: pendingCount,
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
                              _loadData();
                            },
                            onToggle: (_) => _toggleReminder(job),
                          );
                        }),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildFilters() {
    final filters = ['Upcoming', 'Overdue', 'Disabled', 'All'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ChoiceChip(
              label: Text(AppLocalizations.getText(f.toLowerCase())),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _selectedFilter = f;
                    _applyFilter();
                  });
                }
              },
              selectedColor: AppColors.primaryPurple,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.secondaryText,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                fontSize: 13,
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
    );
  }

  Widget _buildEmptyState() {
    String msgKey = 'no_upcoming';
    if (_selectedFilter == 'Overdue') msgKey = 'no_overdue';
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.secondaryText.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.getText(msgKey),
            style: AppTextStyles.bodyM.copyWith(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

