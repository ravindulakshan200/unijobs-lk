import 'package:flutter/material.dart';

class AppShadows {
  static List<BoxShadow> premium = [
    BoxShadow(
      color: const Color(0xFF121A2F).withValues(alpha: 0.05),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: const Color(0xFF121A2F).withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> soft = [
    BoxShadow(
      color: const Color(0xFF121A2F).withValues(alpha: 0.04),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}
