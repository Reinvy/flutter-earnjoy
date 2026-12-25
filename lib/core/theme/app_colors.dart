import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background — Deep Navy
  static const background = Color(0xFF0A0E1A);
  static const surface = Color(0xFF111827);
  static const surfaceHigh = Color(0xFF1C2030);
  static const surfaceElevated = Color(0xFF23293D);

  // Primary — Warm Amber-Orange Sunrise
  static const primary = Color(0xFFF97316);
  static const primaryLight = Color(0xFFFBBF24);
  static const primaryDim = Color(0x22F97316);

  // Gradient pair — dipakai via AppGradients
  static const gradientStart = Color(0xFFF97316);
  static const gradientEnd = Color(0xFFFBBF24);

  // Text (kontras ditingkatkan untuk keterbacaan dark mode)
  static const textPrimary = Color(0xFFF5F6FA);
  static const textSecondary = Color(0xFF9EA3BC);
  static const textDisabled = Color(0xFF6E738E);

  // Semantic
  static const success = Color(0xFF3EC193);
  static const warning = Color(0xFFF5A623);
  static const error = Color(0xFFEC5B5B);
  static const info = Color(0xFF56CFE1);

  // Borders & Glass
  static const glassBorder = Color(0x14FFFFFF);
  static const glassBorderStrong = Color(0x26FFFFFF);

  // Reward Category Colors
  static const rewardFood = Color(0xFFFF8C42);
  static const rewardEntertainment = Color(0xFFF97316);
  static const rewardShopping = Color(0xFFFF6B9D);
  static const rewardExperience = Color(0xFF56CFE1);
  static const rewardSelfGrowth = Color(0xFF3EC193);
  static const rewardRest = Color(0xFFB5838D);

  // Badge Rarity Colors
  static const rarityCommon = Color(0xFF9EA3BC);
  static const rarityRare = Color(0xFF56CFE1);
  static const rarityEpic = Color(0xFFF97316);
  static const rarityLegendary = Color(0xFFFBBF24);

  // Level / Tier Colors
  static const tierNovice = Color(0xFF9EA3BC);
  static const tierApprentice = Color(0xFF56CFE1);
  static const tierPractitioner = Color(0xFF3EC193);
  static const tierAchiever = Color(0xFFF97316);
  static const tierExpert = Color(0xFFFBBF24);
  static const tierMaster = Color(0xFFFF6B6B);
  static const tierLegend = Color(0xFFFFD700);

  // Chart palette
  static const chartPalette = <Color>[
    primary,
    info,
    success,
    rewardShopping,
    warning,
    rewardRest,
    error,
    primaryLight,
  ];

  static Color activityColorFor(String name, {bool isNegative = false}) {
    if (isNegative) return error;
    return switch (name.toLowerCase()) {
      'work' || 'kerja' => rewardEntertainment,
      'study' || 'belajar' => info,
      'health' || 'kesehatan' => success,
      'hobby' || 'hobi' => rewardShopping,
      'fun' || 'hiburan' => rewardFood,
      'doomscroll' => error,
      _ => primaryLight,
    };
  }

  static Color rewardColorForCategory(String category) {
    return switch (category) {
      'food' => rewardFood,
      'entertainment' => rewardEntertainment,
      'shopping' => rewardShopping,
      'experience' => rewardExperience,
      'self_growth' => rewardSelfGrowth,
      'rest' => rewardRest,
      _ => textSecondary,
    };
  }

  static Color tierColorFor(String tier) {
    return switch (tier) {
      'Novice' => tierNovice,
      'Apprentice' => tierApprentice,
      'Practitioner' => tierPractitioner,
      'Achiever' => tierAchiever,
      'Expert' => tierExpert,
      'Master' => tierMaster,
      'Legend' => tierLegend,
      _ => tierApprentice,
    };
  }

  static Color rarityColorFor(int rarity) {
    return switch (rarity) {
      1 => rarityCommon,
      2 => rarityRare,
      3 => rarityEpic,
      4 => rarityLegendary,
      _ => textDisabled,
    };
  }
}
