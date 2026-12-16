import 'package:flutter/material.dart';

/// Centralized color tokens for BTool (Light & Dark).
///
/// Inspired by badminton courts (fresh emerald green), deep navy contrast,
/// and shuttlecock amber accents.
abstract final class AppColors {
  static const Color primary = Color(0xFF16A34A); // Court Emerald
  static const Color primaryLight = Color(0xFF22C55E);
  static const Color primaryContainer = Color(0xFFDCFCE7);
  static const Color onPrimaryContainer = Color(0xFF14532D);

  static const Color secondary = Color(0xFF0F172A); // Deep Navy
  static const Color secondaryContainer = Color(0xFFE2E8F0);
  static const Color onSecondaryContainer = Color(0xFF1E293B);

  static const Color accent = Color(0xFFF59E0B); // Shuttlecock Amber
  static const Color accentContainer = Color(0xFFFEF3C7);
  static const Color onAccentContainer = Color(0xFF78350F);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color error = Color(0xFFDC2626);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);

  // Dark mode tokens
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceVariant = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkPrimaryContainer = Color(0xFF14532D);
  static const Color darkOnPrimaryContainer = Color(0xFFBBF7D0);
  static const Color darkAccentContainer = Color(0xFF78350F);
  static const Color darkOnAccentContainer = Color(0xFFFEF3C7);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkErrorContainer = Color(0xFF7F1D1D);
}
