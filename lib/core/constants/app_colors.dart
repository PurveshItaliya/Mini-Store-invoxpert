// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';

/// Centralized color palette for MINI STORE.
///
/// Uses [defaultPrimary] as the fallback brand color and resolves [primary]
/// and [primaryLight] dynamically from [ThemeController] when API settings load.
class AppColors {
  AppColors._();

  // ── Base Colors ──────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Colors.transparent;

  // ── Brand & Dynamic Primary Colors ───────────────────────
  static const Color defaultPrimary = Color(0xFF1D61E7);
  static const Color defaultPrimaryLight = Color(0xFFEFF4FF);

  static Color get primary => ThemeController.to.primaryColor.value;
  static Color get primaryLight => ThemeController.to.primaryLightColor;

  // ── Text Colors ──────────────────────────────────────────
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);

  // ── Surface & Border Colors ──────────────────────────────
  static const Color scaffoldBg = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);

  // ── Toast & Alert Messages ───────────────────────────────
  static const Color toastSuccessBg = Color(0xFFF0FDF4);
  static const Color toastSuccessBorder = Color(0xFF86EFAC);
  static const Color toastSuccessIcon = Color(0xFF22C55E);
  static const Color toastInfoBg = Color(0xFFEFF4FF);
  static const Color toastInfoBorder = Color(0xFFBFDBFE);
  static const Color toastInfoIcon = Color(0xFF3B82F6);
  static const Color toastWarningBg = Color(0xFFFFFBEB);
  static const Color toastWarningBorder = Color(0xFFFDE68A);
  static const Color toastWarningIcon = Color(0xFFF59E0B);
  static const Color toastErrorBg = Color(0xFFFEF2F2);
  static const Color toastErrorBorder = Color(0xFFFECACA);
  static const Color toastErrorIcon = Color(0xFFEF4444);
}
