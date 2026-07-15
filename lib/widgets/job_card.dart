import 'package:flutter/material.dart';
import '../models/job.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_shadows.dart';
import '../localization/app_localizations.dart';
import '../utils/job_filter_utils.dart';
import '../services/profile_session.dart';
import 'premium_card.dart';
import 'status_badge.dart';

class JobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final String? skillMatchText;

  const JobCard({
    super.key,
    required this.job,
    required this.onTap,
    required this.onDelete,
    this.skillMatchText,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasSkillMatch =
        ProfileSession.instance.studentSkills.isNotEmpty &&
        job.requiredSkills.isNotEmpty;
    final int matchScore = JobFilterUtils.calculateSkillMatch(
      job.requiredSkills,
    ).toInt();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: onTap,
        child: PremiumCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 24,
          shadow: AppShadows.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCompanyAvatar(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.jobTitle.isEmpty ? 'Untitled Job' : job.jobTitle,
                          style: AppTextStyles.bodyL.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          job.companyName.isEmpty
                              ? 'Unknown Company'
                              : job.companyName,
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
                  const SizedBox(width: 8),
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildInfoItem(
                    Icons.location_on_outlined,
                    job.location.isEmpty
                        ? AppLocalizations.getText('not_specified')
                        : job.location,
                  ),
                  const SizedBox(width: 16),
                  _buildInfoItem(
                    Icons.calendar_today_outlined,
                    job.deadline.isEmpty
                        ? AppLocalizations.getText('no_deadline')
                        : job.deadline,
                  ),
                  const Spacer(),
                  if (hasSkillMatch) _buildSkillMatchBadge(matchScore),
                ],
              ),
              if (job.deadline.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildDeadlineUrgencyBadge(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyAvatar() {
    final initials = job.companyName.isNotEmpty
        ? job.companyName.substring(0, 1).toUpperCase()
        : '?';
    final colors = [
      AppColors.primaryPurple,
      AppColors.primaryBlue,
      AppColors.success,
      AppColors.warning,
      AppColors.error,
    ];
    final color = colors[job.companyName.length % colors.length];

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return StatusBadge(
      text: AppLocalizations.getText(job.status.toLowerCase()),
      color: _getStatusColor(job.status),
      isCompact: true,
    );
  }

  Widget _buildSkillMatchBadge(int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.softLavender,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 14,
            color: AppColors.primaryPurple,
          ),
          const SizedBox(width: 4),
          Text(
            '$score%',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primaryPurple,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.secondaryText),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDeadlineUrgencyBadge() {
    final dt = JobFilterUtils.parseDeadline(job.deadline);
    if (dt == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadlineDate = DateTime(dt.year, dt.month, dt.day);
    final diff = deadlineDate.difference(today).inDays;

    String text = '';
    Color color = AppColors.success;
    IconData icon = Icons.timer_outlined;

    if (diff < 0) {
      text = AppLocalizations.getText('overdue');
      color = AppColors.error;
      icon = Icons.error_outline_rounded;
    } else if (diff == 0) {
      text = AppLocalizations.getText('deadline_today');
      color = AppColors.warning;
      icon = Icons.priority_high_rounded;
    } else if (diff == 1) {
      text = AppLocalizations.getText('day_left');
      color = AppColors.warning;
    } else if (diff <= 7) {
      text = '$diff ${AppLocalizations.getText('days_left')}';
      color = AppColors.warning;
    } else {
      return const SizedBox.shrink(); // Don't show urgency if more than 7 days
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Saved':
        return AppColors.primaryBlue;
      case 'Applied':
        return AppColors.primaryPurple;
      case 'Interview':
        return AppColors.warning;
      case 'Offer':
        return AppColors.success;
      case 'Rejected':
        return AppColors.error;
      default:
        return AppColors.secondaryText;
    }
  }
}
