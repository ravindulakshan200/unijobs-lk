import 'package:flutter/material.dart';
import '../models/job.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_shadows.dart';
import '../utils/job_filter_utils.dart';
import 'premium_card.dart';
import 'status_badge.dart';

class CompactJobCard extends StatelessWidget {
  final Job job;
  final VoidCallback onTap;

  const CompactJobCard({super.key, required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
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

    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        padding: const EdgeInsets.all(12),
        borderRadius: 20,
        shadow: AppShadows.soft,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.jobTitle,
                    style: AppTextStyles.bodyM.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    job.companyName,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryPurple,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildDeadlineBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlineBadge() {
    if (job.deadline.isEmpty) return const SizedBox.shrink();

    final dt = JobFilterUtils.parseDeadline(job.deadline);
    Color color = AppColors.primaryPurple;

    if (dt != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final diff = dt.difference(today).inDays;

      if (diff < 0) {
        color = AppColors.error;
      } else if (diff <= 3) {
        color = AppColors.warning;
      } else {
        color = AppColors.success;
      }
    }

    return StatusBadge(text: job.deadline, color: color, isCompact: true);
  }
}
