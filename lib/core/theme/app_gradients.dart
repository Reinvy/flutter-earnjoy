import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  AppGradients._();

  static const primary = LinearGradient(
    colors: [AppColors.gradientStart, AppColors.gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primarySoft = LinearGradient(
    colors: [Color(0xE6F97316), Color(0xE6FBBF24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const subtle = LinearGradient(
    colors: [Color(0x1AF97316), Color(0x0AFBBF24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const heroGlow = RadialGradient(
    colors: [Color(0x28F97316), Color(0x00000000)],
    radius: 0.85,
  );

  static const progressFill = LinearGradient(
    colors: [AppColors.gradientStart, AppColors.gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const glassOverlay = LinearGradient(
    colors: [Color(0x10FFFFFF), Color(0x03FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const cardSurface = LinearGradient(
    colors: [Color(0xFF171E31), Color(0xFF111827)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const success = LinearGradient(
    colors: [Color(0xFF3EC193), Color(0xFF2EAF83)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const error = LinearGradient(
    colors: [Color(0xFFEC5B5B), Color(0xFFD94444)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
