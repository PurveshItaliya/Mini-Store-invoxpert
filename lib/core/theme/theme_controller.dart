// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';

/// Global theme state controller managing the dynamic API color across the app.
///
/// Falls back to [AppColors.white] whenever no color is provided by the API.
class ThemeController extends GetxService {
  static ThemeController get to => Get.isRegistered<ThemeController>()
      ? Get.find<ThemeController>()
      : Get.put<ThemeController>(ThemeController(), permanent: true);

  /// Active background/theme color from API, defaulting to [AppColors.white].
  final Rx<Color> themeColor = AppColors.white.obs;

  /// Whether a custom API color (different from [AppColors.white]) is active.
  bool get hasCustomThemeColor => themeColor.value != AppColors.white;

  /// High-contrast foreground color for text and icons rendered over [themeColor].
  Color get foregroundColor {
    final isDark =
        ThemeData.estimateBrightnessForColor(themeColor.value) ==
        Brightness.dark;
    return isDark ? AppColors.white : AppColors.textDark;
  }

  /// Updates [themeColor] from a hex color string, falling back to [AppColors.white].
  void setThemeColorFromHex(String? hexString) {
    themeColor.value = parseHexColor(hexString);
  }

  /// Resets [themeColor] back to the default [AppColors.white].
  void resetThemeColor() {
    themeColor.value = AppColors.white;
  }

  /// Parses `#RRGGBB`, `#AARRGGBB`, or `0xAARRGGBB` into a [Color].
  /// Returns [AppColors.white] when null, empty, or invalid.
  static Color parseHexColor(String? hexString) {
    if (hexString == null) return AppColors.white;
    var cleaned = hexString.trim();
    if (cleaned.isEmpty) return AppColors.white;

    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.toLowerCase().startsWith('0x')) {
      cleaned = cleaned.substring(2);
    }

    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    if (cleaned.length != 8) return AppColors.white;

    final value = int.tryParse(cleaned, radix: 16);
    return value != null ? Color(value) : AppColors.white;
  }
}

