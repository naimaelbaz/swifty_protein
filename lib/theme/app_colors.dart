import 'dart:ui';
import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color background3d;
  final Color surface;
  final Color proteinAccent;
  final Color secondary;
  final Color fillColor;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color clear;
  final Color errorMsg;
  final double transparent;

  const AppColors({
    required this.background,
    required this.background3d,
    required this.surface,
    required this.proteinAccent,
    required this.secondary,
    required this.fillColor,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.clear,
    required this.errorMsg,
    required this.transparent,
  });

  static const dark = AppColors(
    background: Color(0xFF030609),
    background3d: Color(0xFF060b18),
    surface: Color(0xFF0F1526),
    proteinAccent: Color(0xFFFFFFFF),
    secondary: Color(0xFF364D6A),
    fillColor: Color(0xFF1B2438),
    accent: Color(0xFF00C8B1),
    textPrimary: Colors.white,
    textSecondary: Color(0xFF7A93B5),
    border: Color(0xFF1E2D46),
    clear: Color(0xFF2A1418),
    errorMsg: Color(0xFFFF4668),
    transparent: 0.12,
  );

  static const light = AppColors(
    background: Color(0xFFF5F7FA),
    background3d: Color(0xFFF5F7FA),
    surface: Colors.white,
    proteinAccent: Color(0xFF000000),
    secondary: Color(0XFFC0D0E2),
    fillColor: Color(0xFFE6EFF8),
    accent: Color(0xFF007A8E),
    textPrimary: Color(0xFF0C1524),
    textSecondary: Color(0xFF476080),
    border: Color(0xFFCDD9ED),
    clear: Color(0x14C41E3C),
    errorMsg: Color(0xFFC41E3C),
    transparent: 0.08,
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? background3d,
    Color? surface,
    Color? proteinAccent,
    Color? secondary,
    Color? fillColor,
    Color? accent,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? clear,
    Color? errorMsg,
    double? transparent,
  }) {
    return AppColors(
      background: background ?? this.background,
      background3d: background3d ?? this.background3d,
      surface: surface ?? this.surface,
      proteinAccent: proteinAccent ?? this.proteinAccent,
      secondary: secondary ?? this.secondary,
      fillColor: fillColor ?? this.fillColor,
      accent: accent ?? this.accent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      clear: clear ?? this.clear,
      errorMsg: errorMsg ?? this.errorMsg,
      transparent: transparent ?? this.transparent,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      background3d: Color.lerp(background3d, other.background3d, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      proteinAccent: Color.lerp(proteinAccent, other.proteinAccent, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      fillColor: Color.lerp(fillColor, other.fillColor, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      clear: Color.lerp(clear, other.clear, t)!,
      errorMsg: Color.lerp(errorMsg, other.errorMsg, t)!,
      transparent: lerpDouble(transparent, other.transparent, t)!,
    );
  }
}