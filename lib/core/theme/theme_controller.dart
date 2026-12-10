// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';

/// Global theme state controller managing the dynamic API color across the app.
///
/// Bar surfaces ([themeColor]) fall back to [AppColors.white], while brand
/// accents ([primaryColor]) fall back to [AppColors.defaultPrimary].
class ThemeController extends GetxService {
  static ThemeController get to => Get.isRegistered<ThemeController>()
      ? Get.find<ThemeController>()
      : Get.put<ThemeController>(ThemeController(), permanent: true);

  /// Active bar background color from API, defaulting to [AppColors.white].
  final Rx<Color> themeColor = AppColors.white.obs;

  /// Active primary accent color from API, defaulting to [AppColors.defaultPrimary].
  final Rx<Color> primaryColor = AppColors.defaultPrimary.obs;

  /// Whether a custom API color is active.
  bool get hasCustomThemeColor => themeColor.value != AppColors.white;

  /// Soft tint derived from [primaryColor], or [AppColors.defaultPrimaryLight] by default.
  Color get primaryLightColor => hasCustomThemeColor
      ? primaryColor.value.withValues(alpha: 0.14)
      : AppColors.defaultPrimaryLight;

  /// High-contrast foreground color for text and icons rendered over [themeColor].
  Color get foregroundColor {
    final isDark =
        ThemeData.estimateBrightnessForColor(themeColor.value) ==
        Brightness.dark;
    return isDark ? AppColors.white : AppColors.textDark;
  }

  /// High-contrast foreground color for text and icons rendered over [primaryColor].
  Color get primaryForegroundColor {
    final isDark =
        ThemeData.estimateBrightnessForColor(primaryColor.value) ==
        Brightness.dark;
    return isDark ? AppColors.white : AppColors.textDark;
  }

  /// Updates [themeColor] and [primaryColor] from a hex string, falling back to defaults.
  void setThemeColorFromHex(String? hexString) {
    final parsed = tryParseHexColor(hexString);
    if (parsed == null) {
      resetThemeColor();
      return;
    }
    themeColor.value = parsed;
    primaryColor.value = parsed;
  }

  /// Resets [themeColor] to [AppColors.white] and [primaryColor] to [AppColors.defaultPrimary].
  void resetThemeColor() {
    themeColor.value = AppColors.white;
    primaryColor.value = AppColors.defaultPrimary;
  }

  /// Parses `#RRGGBB`, `#AARRGGBB`, or `0xAARRGGBB` into a [Color].
  /// Returns `null` when null, empty, or invalid.
  static Color? tryParseHexColor(String? hexString) {
    if (hexString == null) return null;
    var cleaned = hexString.trim();
    if (cleaned.isEmpty) return null;

    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.toLowerCase().startsWith('0x')) {
      cleaned = cleaned.substring(2);
    }

    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    if (cleaned.length != 8) return null;

    final value = int.tryParse(cleaned, radix: 16);
    return value != null ? Color(value) : null;
  }

  /// Parses a hex string into a [Color], falling back to [AppColors.white].
  static Color parseHexColor(String? hexString) =>
      tryParseHexColor(hexString) ?? AppColors.white;
}
