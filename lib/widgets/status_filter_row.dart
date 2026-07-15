import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_gradients.dart';
import '../utils/job_status.dart';
import '../localization/app_localizations.dart';

class StatusFilterRow extends StatelessWidget {
  final Set<String> selectedStatuses;
  final Function(String, bool) onStatusSelected;

  const StatusFilterRow({
    super.key,
    required this.selectedStatuses,
    required this.onStatusSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          _buildChip(
            label: AppLocalizations.getText('all'),
            isSelected: selectedStatuses.isEmpty,
            onTap: () => onStatusSelected('All', true),
          ),
          ...JobStatus.all.map((status) {
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildChip(
                label: AppLocalizations.getText(status.toLowerCase()),
                isSelected: selectedStatuses.contains(status),
                onTap: () => onStatusSelected(
                  status,
                  !selectedStatuses.contains(status),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppGradients.primary : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.border,
            width: 1,
          ),
          boxShadow: isSelected
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isSelected ? Colors.white : AppColors.secondaryText,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
