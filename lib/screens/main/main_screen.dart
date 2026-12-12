// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/screens/home/category_screen.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/home/home_screen.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_screen.dart';
import 'package:mini_store_application/screens/view_card/view_card_screen.dart';

import 'main_controller.dart';
import 'widgets/custom_bottom_bar.dart';

/// Root shell screen hosting the 3 bottom navigation tabs:
/// Home, View Card, and My Profile.
class MainScreen extends GetView<MainController> {
  const MainScreen({super.key});

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      controller.onVerticalScroll(notification.scrollDelta ?? 0.0);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeIndex = controller.currentIndex.value;
      final hasCategories = Get.isRegistered<HomeController>() &&
          Get.find<HomeController>().hasCategories;
      final showPrice = Get.isRegistered<HomeController>()
          ? Get.find<HomeController>().showPrice
          : true;
      final itemCount = controller.cardItemCount.value;
      final totalAmount = controller.cardTotalAmount.value;
      final isOnCartTab = activeIndex == 1 && !hasCategories;
      final showCartPill = itemCount > 0 && !isOnCartTab;

      final pages = [
        const HomeScreen(),
        hasCategories ? const CategoryScreen() : const ViewCardScreen(),
        const MyProfileScreen(),
      ];

      return PopScope(
        canPop: activeIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && activeIndex != 0) {
            controller.goToHome();
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          extendBody: true,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: IndexedStack(index: activeIndex, children: pages),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: MediaQuery.viewPaddingOf(context).bottom + 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CustomBottomBar(
                      currentIndex: activeIndex,
                      cardItemCount: itemCount,
                      isCollapsed: controller.isBarCollapsed.value,
                      showCategoryTab: hasCategories,
                      onTap: controller.changeTab,
                      onExpandTap: controller.expandBar,
                    ),
                    if (showCartPill) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: _BottomCartSummaryPill(
                          itemCount: itemCount,
                          totalAmount: totalAmount,
                          showPrice: showPrice,
                          onTap: () {
                            if (hasCategories) {
                              Get.to(() => const ViewCardScreen());
                            } else {
                              controller.changeTab(1);
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _BottomCartSummaryPill extends StatelessWidget {
  final int itemCount;
  final int totalAmount;
  final bool showPrice;
  final VoidCallback onTap;

  const _BottomCartSummaryPill({
    required this.itemCount,
    required this.totalAmount,
    required this.showPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final primary = ThemeController.to.primaryColor.value;
      final primaryFg = ThemeController.to.primaryForegroundColor;

      return Material(
        color: primary,
        borderRadius: BorderRadius.circular(27),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(27),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.cartActive,
                  size: 17,
                  color: primaryFg,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$itemCount ${itemCount == 1 ? 'Item' : 'Items'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lato(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: primaryFg.withValues(alpha: 0.88),
                          height: 1.1,
                        ),
                      ),
                      if (showPrice)
                        Text(
                          '₹${_formatPrice(totalAmount)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.lato(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: primaryFg,
                            height: 1.2,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: primaryFg,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  String _formatPrice(int value) {
    final str = value.toString();
    if (str.length <= 3) return str;
    final lastThree = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i).isEven) {
        buffer.write(',');
      }
      buffer.write(rest[i]);
    }
    return '$buffer,$lastThree';
  }
}
