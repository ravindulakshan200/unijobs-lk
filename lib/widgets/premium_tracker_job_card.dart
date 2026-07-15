import 'package:flutter/material.dart';
import '../models/job.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_ui_utils.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import 'status_badge.dart';
import 'status_pipeline.dart';

class PremiumTrackerJobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  final Function(String) onStatusChange;

  const PremiumTrackerJobCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColor = JobUIUtils.getAvatarColor(job.companyName);
    final initials = JobUIUtils.getInitials(job.companyName);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: avatarColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: avatarColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.jobTitle,
                          style: AppTextStyles.bodyL.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          job.companyName,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _buildStatusMenu(context),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge(
                    text: AppLocalizations.getText(job.status.toLowerCase()),
                    color: _getStatusColor(job.status),
                    isCompact: true,
                  ),
                  if (job.deadline.isNotEmpty)
                    Text(
                      _getDeadlineText(job.deadline),
                      style: AppTextStyles.caption.copyWith(
                        color: _getDeadlineColor(job.deadline),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              StatusPipeline(currentStatus: job.status),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.secondaryText),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: onStatusChange,
      itemBuilder: (context) =>
          ['Saved', 'Applied', 'Interview', 'Offer', 'Rejected']
              .map(
                (s) => PopupMenuItem(
                  value: s,
                  child: Row(
                    children: [
                      Icon(
                        s == job.status
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 18,
                        color: s == job.status
                            ? AppColors.primaryPurple
                            : AppColors.secondaryText,
                      ),
                      const SizedBox(width: 12),
                      Text(AppLocalizations.getText(s.toLowerCase())),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Applied':
        return AppColors.primaryBlue;
      case 'Interview':
        return AppColors.warning;
      case 'Offer':
        return AppColors.success;
      case 'Rejected':
        return AppColors.error;
      default:
        return AppColors.primaryPurple;
    }
  }

  Color _getDeadlineColor(String deadline) {
    DateTime? dt = JobFilterUtils.parseDeadline(deadline);
    if (dt == null) return AppColors.secondaryText;
    final diff = dt.difference(DateTime.now()).inDays;
    if (diff < 0) return AppColors.error;
    if (diff <= 3) return AppColors.warning;
    return AppColors.success;
  }

  String _getDeadlineText(String deadline) {
    DateTime? dt = JobFilterUtils.parseDeadline(deadline);
    if (dt == null) return '';
    final diff = dt.difference(DateTime.now()).inDays;
    if (diff < 0) return AppLocalizations.getText('overdue');
    if (diff == 0) return AppLocalizations.getText('today');
    return '$diff ${AppLocalizations.getText('days_left')}';
  }
}
