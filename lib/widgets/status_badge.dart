import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  final bool isCompact;

  const StatusBadge({
    super.key,
    required this.text,
    required this.color,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 12,
        vertical: isCompact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(isCompact ? 8 : 12),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontSize: isCompact ? 10 : 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
