import 'package:flutter/material.dart';

class JobUIUtils {
  static Color getAvatarColor(String name) {
    if (name.isEmpty) return const Color(0xFF7C4DFF);

    final int hash = name.toLowerCase().hashCode;
    final List<Color> colors = [
      const Color(0xFF7C4DFF), // Purple
      const Color(0xFF3D6BFF), // Blue
      const Color(0xFF20B779), // Green
      const Color(0xFFFF9F32), // Orange
      const Color(0xFFFF5C6C), // Pink/Red
      const Color(0xFF00BCD4), // Cyan
      const Color(0xFF9C27B0), // Deep Purple
      const Color(0xFF3F51B5), // Indigo
    ];

    return colors[hash.abs() % colors.length];
  }

  static String getInitials(String name) {
    if (name.isEmpty) return '?';

    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  static String shortenUrl(String url) {
    if (url.isEmpty) return '';

    String cleanUrl = url.replaceFirst(RegExp(r'^https?://'), '');
    cleanUrl = cleanUrl.replaceFirst(RegExp(r'^www\.'), '');

    if (cleanUrl.length > 30) {
      return '${cleanUrl.substring(0, 27)}...';
    }
    return cleanUrl;
  }
}
