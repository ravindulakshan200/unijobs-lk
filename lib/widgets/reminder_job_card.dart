import 'package:flutter/material.dart';
import '../models/job.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_ui_utils.dart';
import '../localization/app_localizations.dart';
import 'status_badge.dart';

class ReminderJobCard extends StatelessWidget {
  final Job job;
  final bool isOverdue;
  final int pendingCount;
  final VoidCallback onTap;
  final Function(bool) onToggle;

  const ReminderJobCard({
    super.key,
    required this.job,
    required this.isOverdue,
    required this.pendingCount,
    required this.onTap,
    required this.onToggle,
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
        border: Border.all(
          color: isOverdue ? AppColors.error.withValues(alpha: 0.3) : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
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
                          style: AppTextStyles.bodyL.copyWith(fontWeight: FontWeight.w800),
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
                  if (!isOverdue)
                    Switch(
                      value: job.reminderEnabled,
                      onChanged: onToggle,
                      activeTrackColor: AppColors.primaryPurple,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.event_available_rounded, size: 14, color: AppColors.secondaryText),
                      const SizedBox(width: 6),
                      Text(
                        '${AppLocalizations.getText('deadline')}: ${job.deadline}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  if (isOverdue)
                    StatusBadge(
                      text: AppLocalizations.getText('overdue'),
                      color: AppColors.error,
                      isCompact: true,
                    )
                  else if (job.reminderEnabled)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_active_rounded, size: 12, color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(
                            '$pendingCount ${AppLocalizations.getText('active_reminders')}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
