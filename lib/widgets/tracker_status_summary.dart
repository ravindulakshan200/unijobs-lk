import 'package:flutter/material.dart';
import '../models/dashboard_stats.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';

class TrackerStatusSummary extends StatelessWidget {
  final DashboardStats stats;
  final String selectedStatus;
  final Function(String) onStatusSelected;

  const TrackerStatusSummary({
    super.key,
    required this.stats,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          _buildSummaryItem('All', stats.totalCount, AppColors.primaryPurple),
          _buildSummaryItem('Saved', stats.savedCount, AppColors.primaryPurple),
          _buildSummaryItem(
            'Applied',
            stats.appliedCount,
            AppColors.primaryBlue,
          ),
          _buildSummaryItem(
            'Interview',
            stats.interviewCount,
            AppColors.warning,
          ),
          _buildSummaryItem('Offer', stats.offerCount, AppColors.success),
          _buildSummaryItem('Rejected', stats.rejectedCount, AppColors.error),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String status, int count, Color color) {
    final bool isSelected = selectedStatus == status;
    final String label = status == 'All'
        ? AppLocalizations.getText('all')
        : AppLocalizations.getText(status.toLowerCase());

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => onStatusSelected(status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? Colors.white : AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected ? Colors.white : AppColors.secondaryText,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
