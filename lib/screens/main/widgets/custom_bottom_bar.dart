// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';

/// Immutable metadata describing a single bottom navigation tab.
class BottomBarItemData {
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;

  const BottomBarItemData({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });
}

/// Light floating pill bottom navigation bar for MINI STORE with 3 primary tabs:
/// Home, View Card, and My Profile.
class CustomBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cardItemCount;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cardItemCount = 0,
  });

  static const List<BottomBarItemData> items = [
    BottomBarItemData(
      label: AppStrings.navHome,
      activeIcon: AppIcons.homeActive,
      inactiveIcon: AppIcons.homeInactive,
    ),
    BottomBarItemData(
      label: AppStrings.navViewCard,
      activeIcon: AppIcons.cartActive,
      inactiveIcon: AppIcons.cartInactive,
    ),
    BottomBarItemData(
      label: AppStrings.navMyProfile,
      activeIcon: AppIcons.profileActive,
      inactiveIcon: AppIcons.profileInactive,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.to;

    return Obx(() {
      final barColor = themeController.themeColor.value;
      final fgColor = themeController.foregroundColor;
      final isDefaultWhite = barColor == AppColors.white;

      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDefaultWhite
                        ? AppColors.borderLight
                        : fgColor.withValues(alpha: 0.16),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textDark.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = index == currentIndex;
                    final badgeCount = index == 1 ? cardItemCount : 0;

                    return Expanded(
                      child: _FloatingPillTabItem(
                        item: item,
                        isSelected: isSelected,
                        badgeCount: badgeCount,
                        barColor: barColor,
                        fgColor: fgColor,
                        isDefaultWhite: isDefaultWhite,
                        onTap: () {
                          if (!isSelected) {
                            HapticFeedback.selectionClick();
                          }
                          onTap(index);
                        },
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _FloatingPillTabItem extends StatelessWidget {
  final BottomBarItemData item;
  final bool isSelected;
  final int badgeCount;
  final Color barColor;
  final Color fgColor;
  final bool isDefaultWhite;
  final VoidCallback onTap;

  const _FloatingPillTabItem({
    required this.item,
    required this.isSelected,
    required this.badgeCount,
    required this.barColor,
    required this.fgColor,
    required this.isDefaultWhite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkBar =
        ThemeData.estimateBrightnessForColor(barColor) == Brightness.dark;
    final contentColor = isDefaultWhite
        ? (isSelected ? AppColors.primary : AppColors.textMuted)
        : (isSelected ? fgColor : fgColor.withValues(alpha: 0.72));

    final selectedBg = isDefaultWhite
        ? AppColors.primaryLight
        : AppColors.white.withValues(alpha: isDarkBar ? 0.2 : 0.72);
    final selectedBorder = isDefaultWhite
        ? AppColors.primary
        : fgColor.withValues(alpha: 0.25);

    final badgeBg = isDefaultWhite ? AppColors.primary : fgColor;
    final badgeBorder = isDefaultWhite
        ? (isSelected ? AppColors.primaryLight : AppColors.white)
        : barColor;
    final badgeTextColor = isDefaultWhite
        ? AppColors.white
        : (isDarkBar ? AppColors.textDark : AppColors.white);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: isSelected
            ? BoxDecoration(
                color: selectedBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selectedBorder,
                  width: 1,
                ),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    isSelected ? item.activeIcon : item.inactiveIcon,
                    size: 22,
                    color: contentColor,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -10,
                    top: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: badgeBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lato(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: badgeTextColor,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              style: GoogleFonts.lato(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: contentColor,
                height: 1.1,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
