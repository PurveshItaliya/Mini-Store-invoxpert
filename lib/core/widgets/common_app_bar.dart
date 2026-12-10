// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';

/// Shared AppBar that reacts to the global [ThemeController.themeColor]
/// and adjusts title/icon contrast automatically.
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final TextStyle? titleStyle;
  final Widget? titleWidget;
  final List<Widget>? actions;

  const CommonAppBar({
    super.key,
    required this.title,
    this.titleStyle,
    this.titleWidget,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.to;

    return Obx(() {
      final bgColor = themeController.themeColor.value;
      final fgColor = themeController.foregroundColor;
      final effectiveStyle = (titleStyle ??
              GoogleFonts.lato(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ))
          .copyWith(color: fgColor);

      return AppBar(
        backgroundColor: bgColor,
        foregroundColor: fgColor,
        iconTheme: IconThemeData(color: fgColor),
        actionsIconTheme: IconThemeData(color: fgColor),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: titleWidget ??
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: effectiveStyle,
            ),
        actions: actions,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: AppColors.borderLight,
          ),
        ),
      );
    });
  }
}

