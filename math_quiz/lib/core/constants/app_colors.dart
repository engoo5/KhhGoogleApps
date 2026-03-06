import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryDark = Color(0xFF0F2027);
  static const Color primaryMedium = Color(0xFF203A43);
  static const Color primaryLight = Color(0xFF2C5364);

  static const Color accentColor = Color(0xFF1BFFFF);
  static const Color secondaryColor = Color(0xFF2E3192);

  static const Color correctColor = Colors.greenAccent;
  static const Color wrongColor = Colors.redAccent;

  static const List<Color> backgroundGradient = [
    primaryDark,
    primaryMedium,
    primaryLight,
  ];
  static const List<Color> primaryGradient = [secondaryColor, accentColor];
}
