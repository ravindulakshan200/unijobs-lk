import 'package:flutter/material.dart';
import '../theme/app_colors.dart' as theme;

// Deprecated: Use lib/theme/app_colors.dart instead.
class AppColors {
  static const Color primary = theme.AppColors.primaryPurple;
  static const Color primaryDark = theme.AppColors.primaryBlue;
  static const Color background = theme.AppColors.background;
  static const Color card = theme.AppColors.card;
  static const Color darkText = theme.AppColors.darkNavy;
  static const Color secondaryText = theme.AppColors.secondaryText;
  static const Color border = theme.AppColors.border;
  static const Color success = theme.AppColors.success;
  static const Color warning = theme.AppColors.warning;
  static const Color danger = theme.AppColors.error;
  static const Color softBlue = theme.AppColors.softLavender;

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
}

// Deprecated: Use lib/theme/app_shadows.dart instead.
class AppShadows {
  static List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> soft3D = [
    BoxShadow(color: Colors.white, offset: const Offset(-4, -4), blurRadius: 8),
  ];
}
