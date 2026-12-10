// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/screens/home/home_screen.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_screen.dart';
import 'package:mini_store_application/screens/view_card/view_card_screen.dart';

import 'main_controller.dart';
import 'widgets/custom_bottom_bar.dart';

/// Root shell screen hosting the 3 bottom navigation tabs:
/// Home, View Card, and My Profile.
class MainScreen extends GetView<MainController> {
  const MainScreen({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    ViewCardScreen(),
    MyProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final activeIndex = controller.currentIndex.value;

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
          body: IndexedStack(index: activeIndex, children: _pages),
          bottomNavigationBar: CustomBottomBar(
            currentIndex: activeIndex,
            cardItemCount: controller.cardItemCount.value,
            onTap: controller.changeTab,
          ),
        ),
      );
    });
  }
}
