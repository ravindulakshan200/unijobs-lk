import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';

class EmptyStateDisplay extends StatelessWidget {
  final String status;
  final bool isSearch;
  final VoidCallback onAction;

  const EmptyStateDisplay({
    super.key,
    required this.status,
    this.isSearch = false,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    String title;
    String subtitle;
    IconData icon;

    if (isSearch) {
      title = AppLocalizations.getText('no_results');
      subtitle = AppLocalizations.getText('no_results_subtitle');
      icon = Icons.search_off_rounded;
    } else {
      icon = _getIconForStatus(status);
      title = _getTitleForStatus(status);
      subtitle = AppLocalizations.getText('empty_jobs_subtitle');
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppColors.primaryPurple.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 32),
            Text(title, textAlign: TextAlign.center, style: AppTextStyles.h2),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyM.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 40),
            if (!isSearch)
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(AppLocalizations.getText('quick_save')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForStatus(String status) {
    switch (status) {
      case 'Saved':
        return Icons.bookmark_outline_rounded;
      case 'Applied':
        return Icons.send_rounded;
      case 'Interview':
        return Icons.event_rounded;
      case 'Offer':
        return Icons.card_giftcard_rounded;
      case 'Rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.work_outline_rounded;
    }
  }

  String _getTitleForStatus(String status) {
    switch (status) {
      case 'Saved':
        return AppLocalizations.getText('no_saved_jobs');
      case 'Applied':
        return AppLocalizations.getText('no_applied_jobs');
      case 'Interview':
        return AppLocalizations.getText('no_interviews');
      case 'Offer':
        return AppLocalizations.getText('no_offers');
      case 'Rejected':
        return AppLocalizations.getText('no_rejected_jobs');
      default:
        return AppLocalizations.getText('no_applications');
    }
  }
}
