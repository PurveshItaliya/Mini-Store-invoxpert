// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/screens/main/main_controller.dart';
import 'package:mini_store_application/screens/view_card/view_card_screen.dart';

/// AppBar action button displaying the cart icon and live item count badge.
class AppBarCartButton extends StatelessWidget {
  const AppBarCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = Get.isRegistered<MainController>()
          ? Get.find<MainController>().cardItemCount.value
          : 0;
      final fgColor = ThemeController.to.foregroundColor;
      final primaryColor = ThemeController.to.primaryColor.value;
      final primaryFg = ThemeController.to.primaryForegroundColor;
      final badgeBg = ThemeController.to.hasCustomThemeColor
          ? fgColor
          : primaryColor;
      final badgeFg = ThemeController.to.hasCustomThemeColor
          ? ThemeController.to.themeColor.value
          : primaryFg;

      return IconButton(
        onPressed: () => Get.to(() => const ViewCardScreen()),
        tooltip: 'View Cart',
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(AppIcons.cartInactive, color: fgColor),
            if (count > 0)
              Positioned(
                right: -6,
                top: -5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: ThemeController.to.themeColor.value,
                      width: 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: GoogleFonts.lato(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

