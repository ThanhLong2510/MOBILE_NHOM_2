import 'package:flutter/material.dart';

class AppColors {
  // Primary - Blue (tin cậy, học tập)
  static const Color primary = Color(0xFF5B8DEF);
  static const Color primaryDark = Color(0xFF4A7BD9);
  static const Color primaryLight = Color(0xFF7BA5F7);
  
  // Secondary - Orange
  static const Color secondary = Color(0xFFFF9F66);
  static const Color secondaryLight = Color(0xFFFFB885);
  
  // Status colors
  static const Color success = Color(0xFF66D9A6);
  static const Color warning = Color(0xFFFFCA7A);
  static const Color error = Color(0xFFFF7B7B);
  static const Color info = Color(0xFF64B5F6);
  
  // Neutrals
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C9A);
  static const Color divider = Color(0xFFE8EDF2);
  
  // Part colors
  static const Color part1 = Color(0xFF7E9BF5);     // Blue
  static const Color part2 = Color(0xFFFFB266);     // Orange
  static const Color part3 = Color(0xFF7DDBB7);     // Mint
  static const Color part4 = Color(0xFFFF9EBF);     // Pink
  
  // Gradient colors
  static List<Color> primaryGradient = [
    primary,
    primaryLight,
  ];
  
  static List<Color> backgroundGradient = [
    background,
    surface,
  ];
}