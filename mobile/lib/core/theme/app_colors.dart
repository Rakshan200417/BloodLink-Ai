import 'package:flutter/material.dart';

class AppColors {
  // Primary Clinical Palette
  static const Color primaryMain = Color(0xFF0C549C);
  static const Color primaryDark = Color(0xFF073C6E);
  static const Color primaryLight = Color(0xFFE9F2FA);

  // Functional Semantic Tokens
  static const Color aiIntelligence = Color(0xFF0D9488); // Modern Medical Teal 600
  static const Color aiLight = Color(0xFFF0FDFA);
  static const Color lifeGreen = Color(0xFF10B981); // Emerald 500
  static const Color lifeGreenLight = Color(0xFFECFDF5);
  static const Color criticalRed = Color(0xFFDC2626); // Crimson 600
  static const Color criticalRedLight = Color(0xFFFEF2F2);
  static const Color amberWarning = Color(0xFFD97706); // Amber 600
  static const Color amberWarningLight = Color(0xFFFFFBEB);

  // Action Button Colors
  static const Color btnAdd = Color(0xFF0C549C);
  static const Color btnAddHover = Color(0xFF073C6E);
  static const Color btnEditBg = Color(0xFFE0F2FE);
  static const Color btnEditText = Color(0xFF0284C7);
  static const Color btnDeleteBg = Color(0xFFFEE2E2);
  static const Color btnDeleteText = Color(0xFFDC2626);
  static const Color btnConfirmBg = Color(0xFF10B981);
  static const Color btnConfirmText = Color(0xFFFFFFFF);

  // Surfaces & Canvas
  static const Color canvasTint = Color(0xFFF8FAFC); // Slate 50
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardShadow = Color(0x0D0C549C);

  // Neutral Typography & Borders
  static const Color textHeadline = Color(0xFF0F172A); // Slate 900
  static const Color textBody = Color(0xFF334155); // Slate 700
  static const Color textMuted = Color(0xFF64748B); // Slate 500
  static const Color borderLight = Color(0xFFE2E8F0); // Slate 200
  static const Color borderActive = Color(0xFF0C549C);

  // Status Badges & Indicators
  static const Color badgePendingBg = Color(0xFFEBF4FF);
  static const Color badgePendingText = Color(0xFF2B6CB0);
  static const Color badgeApprovedBg = Color(0xFFECFDF5);
  static const Color badgeApprovedText = Color(0xFF047857);
  static const Color badgeCriticalBg = Color(0xFFFEF2F2);
  static const Color badgeCriticalText = Color(0xFFB91C1C);

  // Semantic Aliases
  static const Color primaryNavy = primaryMain;
  static const Color secondaryNavy = primaryDark;
  static const Color secondaryTeal = aiIntelligence;
  static const Color successGreen = lifeGreen;
  static const Color accentCrimson = criticalRed;
  static const Color backgroundLight = canvasTint;
  static const Color textPrimary = textHeadline;
  static const Color textSecondary = textMuted;
  static const Color surfaceLight = canvasTint;
}
