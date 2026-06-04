import 'package:flutter/material.dart';

/// Application Color Constants
/// All colors used throughout the VAULT application
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // Primary Colors
  static const Color primaryNavy = Color(0xFF1E3A6D); // Dark navy blue
  static const Color primaryDark = Color(0xFF1A2F5A);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF5F5F5); // Light gray/off-white
  static const Color backgroundWhite = Color(0xFFFFFFFF);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E3A6D); // Dark navy
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFFE5E7EB);

  // Status Colors
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color infoBlue = Color(0xFF3B82F6);

  // Neutral Colors
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF3F4F6);
  static const Color neutral200 = Color(0xFFE5E7EB);
  static const Color neutral300 = Color(0xFFD1D5DB);
  static const Color neutral400 = Color(0xFF9CA3AF);
  static const Color neutral500 = Color(0xFF6B7280);
  static const Color neutral600 = Color(0xFF4B5563);
  static const Color neutral700 = Color(0xFF374151);
  static const Color neutral800 = Color(0xFF1F2937);
  static const Color neutral900 = Color(0xFF111827);

  // Shadow Colors
  static const Color shadowLight = Color(0x1F000000); // 12% opacity black
  static const Color shadowMedium = Color(0x33000000); // 20% opacity black
  static const Color shadowDark = Color(0x4D000000); // 30% opacity black
}
