import 'package:flutter/material.dart';

class AppColors {
  // Neon 2048 Dark Mode Palette
  static const Color background = Color(0xFF0F0F1A); // Very deep bluish-black
  static const Color surface = Color(
    0xFF1A1A2E,
  ); // Slightly lighter for grid background

  static const Color primary = Color(0xFF00FFCC); // Neon Cyan
  static const Color accent = Color(0xFFFF007F); // Neon Pink
  static const Color emptyCell = Color(0xFF252542); // Unoccupied cell

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFA1A1BA);

  // Colors for specific tile values
  static Color getTileColor(int value) {
    switch (value) {
      case 2:
        return const Color(0xFF2B2B47);
      case 4:
        return const Color(0xFF38385E);
      case 8:
        return const Color(0xFF5D3A9B);
      case 16:
        return const Color(0xFF8A2BE2); // Blue Violet
      case 32:
        return const Color(0xFFFF007F); // Neon Pink
      case 64:
        return const Color(0xFFFF1493); // Deep Pink
      case 128:
        return const Color(0xFF00FFCC); // Neon Cyan
      case 256:
        return const Color(0xFF00FA9A); // Medium Spring Green
      case 512:
        return const Color(0xFFFFD700); // Gold
      case 1024:
        return const Color(0xFFFFA500); // Orange
      case 2048:
        return const Color(0xFFFF4500); // Orange Red
      default:
        return const Color(0xFFFF0000); // Red for >2048
    }
  }

  static Color getTileTextColor(int value) {
    if (value <= 4) return Colors.white.withAlpha(200);
    if (value == 512 || value == 1024) return Colors.black87;
    return Colors.white;
  }
}
