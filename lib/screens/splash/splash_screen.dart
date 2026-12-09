// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_images.dart';
import 'splash_controller.dart';

/// Splash screen shown on app launch.
/// Displays the official splash logo centered and responsively styled.
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTablet = size.width > 600;

    // Responsive splash logo width clamped for mobile & tablet (Android & iOS)
    final splashWidth = isTablet
        ? (size.width * 0.45).clamp(260.0, 360.0)
        : (size.width * 0.65).clamp(180.0, 260.0);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.94 + (0.06 * value),
                  child: child,
                ),
              );
            },
            child: Hero(
              tag: 'app_splash_logo',
              child: Image.asset(
                AppImages.appLogo,
                width: splashWidth,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
