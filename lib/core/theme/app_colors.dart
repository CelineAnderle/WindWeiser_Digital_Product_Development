import 'package:flutter/material.dart';

/// Farb-Token aus dem WindWeiser Figma-Design.
abstract final class AppColors {
  static const beige = Color(0xFFF5F0E8); // Hintergrund
  static const darkGreen = Color(0xFF3D6B4F); // Primär
  static const lightGreen = Color(0xFF7EA88A);
  static const brown = Color(0xFFD9CDB5);
  static const blue = Color(0xFFA8C5D6);
  static const white = Color(0xFFFFFFFF);

  static const textPrimary = Color(0xFF1F2A24);
  static const textSecondary = Color(0xB3000000); // rgba(0,0,0,0.7)
  static const textMuted = Color(0xFF506056); // gedämpftes Grau-Grün
  static const textOnDark = Color(0xFFFFFFFF);

  // Stufen der Windnadeln (Bundesländer-Sammlung)
  static const bronze = Color(0xFFA86A33);
  static const silber = Color(0xFFA9AEB0);
  static const gold = Color(0xFFC9A227);
}
