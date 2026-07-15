import 'package:flutter/material.dart';
import '../models/job.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_ui_utils.dart';
import '../utils/job_filter_utils.dart';
import '../localization/app_localizations.dart';
import 'status_badge.dart';

class PremiumJobSummaryCard extends StatelessWidget {
  final Job job;
  final double skillMatchScore;

  const PremiumJobSummaryCard({
    super.key,
    required this.job,
    required this.skillMatchScore,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColor = JobUIUtils.getAvatarColor(job.companyName);
    final initials = JobUIUtils.getInitials(job.companyName);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: avatarColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 24,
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
                      job.jobTitle.isEmpty ? 'Untitled Job' : job.jobTitle,
                      style: AppTextStyles.h2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.companyName.isEmpty
                          ? 'Unknown Company'
                          : job.companyName,
                      style: AppTextStyles.bodyL.copyWith(
                        color: AppColors.primaryPurple,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _buildInfoChip(Icons.location_on_outlined, job.location),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.work_outline_rounded, job.jobCategory),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  StatusBadge(
                    text: AppLocalizations.getText(job.status.toLowerCase()),
                    color: _getStatusColor(job.status),
                  ),
                  const SizedBox(width: 8),
                  if (job.deadline.isNotEmpty)
                    StatusBadge(
                      text: _getDeadlineText(job.deadline),
                      color: _getDeadlineColor(job.deadline),
                    ),
                ],
              ),
              if (skillMatchScore > 0) _buildSkillMatchIndicator(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.secondaryText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text.isEmpty ? AppLocalizations.getText('not_specified') : text,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.darkNavy,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillMatchIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryPurple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryPurple.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.psychology_rounded,
            size: 14,
            color: AppColors.primaryPurple,
          ),
          const SizedBox(width: 6),
          Text(
            '${skillMatchScore.toInt()}%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryPurple,
            ),
          ),
        ],
      ),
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
