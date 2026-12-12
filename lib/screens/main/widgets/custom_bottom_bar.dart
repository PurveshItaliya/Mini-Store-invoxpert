// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'dart:ui';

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

/// Floating glassmorphic pill bottom navigation bar with scroll-to-collapse
/// animation and automatic 2-second inactivity expand.
class CustomBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onExpandTap;
  final int cardItemCount;
  final bool isCollapsed;
  final bool showCategoryTab;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onExpandTap,
    this.cardItemCount = 0,
    this.isCollapsed = false,
    this.showCategoryTab = false,
  });

  static const BottomBarItemData _homeItem = BottomBarItemData(
    label: AppStrings.navHome,
    activeIcon: AppIcons.homeActive,
    inactiveIcon: AppIcons.homeInactive,
  );

  static const BottomBarItemData _categoryItem = BottomBarItemData(
    label: AppStrings.navCategory,
    activeIcon: AppIcons.categoryActive,
    inactiveIcon: AppIcons.categoryInactive,
  );

  static const BottomBarItemData _cartItem = BottomBarItemData(
    label: AppStrings.navViewCard,
    activeIcon: AppIcons.cartActive,
    inactiveIcon: AppIcons.cartInactive,
  );

  static const BottomBarItemData _profileItem = BottomBarItemData(
    label: AppStrings.navMyProfile,
    activeIcon: AppIcons.profileActive,
    inactiveIcon: AppIcons.profileInactive,
  );

  List<BottomBarItemData> get _items => [
    _homeItem,
    showCategoryTab ? _categoryItem : _cartItem,
    _profileItem,
  ];

  static const double _barHeight = 54.0;
  static const double _collapsedSize = 54.0;
  static const Duration _morphDuration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final expandedWidth = math.min(screenWidth * 0.64, 228.0);

    return Obx(() {
      // Subscribe to primary color changes from ThemeController.
      final primaryColor = ThemeController.to.primaryColor.value;
      final items = _items;
      final selectedItem = items[currentIndex.clamp(0, items.length - 1)];
      final selectedBadgeCount =
          (!showCategoryTab && currentIndex == 1) ? cardItemCount : 0;

      return ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: AnimatedContainer(
            duration: _morphDuration,
            curve: Curves.easeOutCubic,
            width: isCollapsed ? _collapsedSize : expandedWidth,
            height: _barHeight,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(27),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: isCollapsed
                  ? _CollapsedCircleItem(
                      key: ValueKey('collapsed_$currentIndex'),
                      item: selectedItem,
                      badgeCount: selectedBadgeCount,
                      primaryColor: primaryColor,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onExpandTap?.call();
                      },
                    )
                  : OverflowBox(
                      key: const ValueKey('expanded_row'),
                      maxWidth: expandedWidth - 8,
                      minWidth: 0,
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: expandedWidth - 8,
                        child: Row(
                          children: List.generate(items.length, (index) {
                            final item = items[index];
                            final isSelected = index == currentIndex;
                            final badgeCount =
                                (!showCategoryTab && index == 1)
                                    ? cardItemCount
                                    : 0;

                            return Expanded(
                              child: _GlassPillTabItem(
                                item: item,
                                isSelected: isSelected,
                                badgeCount: badgeCount,
                                primaryColor: primaryColor,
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
        ),
      );
    });
  }
}

class _CollapsedCircleItem extends StatelessWidget {
  final BottomBarItemData item;
  final int badgeCount;
  final Color primaryColor;
  final VoidCallback onTap;

  const _CollapsedCircleItem({
    super.key,
    required this.item,
    required this.badgeCount,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: _TabContent(
          item: item,
          isSelected: true,
          badgeCount: badgeCount,
          primaryColor: primaryColor,
        ),
      ),
    );
  }
}

class _GlassPillTabItem extends StatelessWidget {
  final BottomBarItemData item;
  final bool isSelected;
  final int badgeCount;
  final Color primaryColor;
  final VoidCallback onTap;

  const _GlassPillTabItem({
    required this.item,
    required this.isSelected,
    required this.badgeCount,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.75)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isSelected
              ? Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1.0,
                )
              : null,
        ),
        child: Center(
          child: _TabContent(
            item: item,
            isSelected: isSelected,
            badgeCount: badgeCount,
            primaryColor: primaryColor,
          ),
        ),
      ),
    );
  }
}

class _TabContent extends StatelessWidget {
  final BottomBarItemData item;
  final bool isSelected;
  final int badgeCount;
  final Color primaryColor;

  const _TabContent({
    required this.item,
    required this.isSelected,
    required this.badgeCount,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final contentColor =
        isSelected ? AppColors.white : Colors.white.withValues(alpha: 0.78);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.06 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Icon(
                isSelected ? item.activeIcon : item.inactiveIcon,
                size: 19,
                color: contentColor,
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                right: -9,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 14,
                    minHeight: 14,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: AppColors.white,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          style: GoogleFonts.lato(
            fontSize: 10,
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
    );
  }
}
