import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/job_ui_utils.dart';
import '../localization/app_localizations.dart';

class PremiumLinkCard extends StatelessWidget {
  final String url;
  final VoidCallback onOpen;

  const PremiumLinkCard({super.key, required this.url, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final displayUrl = JobUIUtils.shortenUrl(url);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.link_rounded,
              color: AppColors.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.getText('job_link_card'),
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayUrl.isEmpty
                      ? AppLocalizations.getText('not_specified')
                      : displayUrl,
                  style: AppTextStyles.bodyM.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
                onPressed: url.isEmpty
                    ? null
                    : () {
                        Clipboard.setData(ClipboardData(text: url));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.getText('summary_copied'),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                tooltip: AppLocalizations.getText('copy_link'),
              ),
              IconButton(
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 20,
                  color: AppColors.primaryPurple,
                ),
                onPressed: url.isEmpty ? null : onOpen,
                tooltip: AppLocalizations.getText('open_link'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
