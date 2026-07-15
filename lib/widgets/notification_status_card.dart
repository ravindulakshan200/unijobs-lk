import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../localization/app_localizations.dart';

class NotificationStatusCard extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onEnable;
  final VoidCallback onTest;

  const NotificationStatusCard({
    super.key,
    required this.isEnabled,
    required this.onEnable,
    required this.onTest,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = isEnabled ? AppColors.success : AppColors.warning;
    final IconData statusIcon = isEnabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded;
    final String statusText = isEnabled ? AppLocalizations.getText('status_enabled') : AppLocalizations.getText('status_disabled');

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusText,
                      style: AppTextStyles.h3.copyWith(color: statusColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEnabled 
                        ? AppLocalizations.getText('motivational_subtitle')
                        : AppLocalizations.getText('permission_required'),
                      style: AppTextStyles.caption.copyWith(color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              if (!isEnabled)
                Expanded(
                  child: ElevatedButton(
                    onPressed: onEnable,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: statusColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(AppLocalizations.getText('enable_notifications')),
                  ),
                )
              else ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onTest,
                    icon: const Icon(Icons.flash_on_rounded, size: 18),
                    label: Text(AppLocalizations.getText('test_notification')),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: statusColor, width: 2),
                      foregroundColor: statusColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
