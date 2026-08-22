import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color grad;
  final Color secondary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color clear;


  const AppColors({
    required this.background,
    required this.surface,
    required this.grad,
    required this.secondary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.clear
  });

  static const dark = AppColors(
    background: Color(0xFF030609),
    surface: Color(0xFF0F1526),
    grad: Color(0xFF0D1629),
    secondary: Color(0xFF364D6A),
    accent: Color(0xFF00C8B1),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF7A93B5),
    border: Color(0xFF1E2D46),
    clear: Color(0xFF2A1418),
  );

  static const light = AppColors(
    background: Color(0xFFF5F7FA),
    surface: Colors.white,
    grad: Color(0xFFE4EEF9),
    secondary: Color(0XFFC0D0E2),
    accent: Color(0xFF007A8E),
    textPrimary: Color(0xFF0C1524),
    textSecondary: Color(0xFF476080),
    border: Color(0xFFCDD9ED),
    clear: Color(0x14C41E3C)

  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}