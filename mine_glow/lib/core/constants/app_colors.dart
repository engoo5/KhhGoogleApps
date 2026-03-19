import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Core palette — Neon Arcade Aesthetic
  static const Color background = Color(0xFF0A0A12);
  static const Color surface = Color(0xFF161626);
  static const Color tileUnrevealed = Color(0xFF2A2A40);
  static const Color tileRevealed = Color(0xFF12121E);
  static const Color tileEdges = Color(0xFF3B3B59);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9E9EAE);

  // Status Colors
  static const Color correct = Color(0xFF39FF14);    // Neon Green
  static const Color wrong = Color(0xFFFF1744);      // Red
  static const Color warning = Color(0xFFFFB300);    // Amber
  
  static const Color flagColor = Color(0xFFFF007F);  // Hot Pink
  static const Color mineColor = Color(0xFFFF1744);  // Red Explosion

  // Number Colors
  static const Map<int, Color> numberColors = {
    1: Color(0xFF00E5FF), // Blue
    2: Color(0xFF39FF14), // Green
    3: Color(0xFFFF007F), // Pink
    4: Color(0xFF9D00FF), // Purple
    5: Color(0xFFFFB300), // Amber
    6: Color(0xFF00FFCC), // Cyan
    7: Color(0xFFFF3300), // Orange
    8: Color(0xFFF2F2F2), // White
  };
}
