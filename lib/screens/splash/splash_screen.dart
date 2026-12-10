// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'splash_controller.dart';

/// Splash screen shown after company selection while storefront data loads.
class SplashScreen extends GetView<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final responsiveFontSize = (screenWidth * 0.068).clamp(20.0, 32.0);
    final displayName = controller.companyName.trim().isNotEmpty
        ? controller.companyName.trim().toUpperCase()
        : AppStrings.appName.toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    displayName,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: responsiveFontSize,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const _ShimmerProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Smooth, seamless shimmer-animated progress bar shown while the background API loads.
class _ShimmerProgressIndicator extends StatefulWidget {
  const _ShimmerProgressIndicator();

  @override
  State<_ShimmerProgressIndicator> createState() =>
      _ShimmerProgressIndicatorState();
}

class _ShimmerProgressIndicatorState extends State<_ShimmerProgressIndicator>
    with SingleTickerProviderStateMixin {
  static const double _trackWidth = 180;
  static const double _trackHeight = 5;
  static const double _shimmerWidth = 96;

  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _slideAnimation = Tween<double>(
      begin: -_shimmerWidth,
      end: _trackWidth,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transparentPrimary = AppColors.primary.withValues(alpha: 0.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: _trackWidth,
        height: _trackHeight,
        color: AppColors.borderLight,
        child: AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_slideAnimation.value, 0),
              child: child,
            );
          },
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: _shimmerWidth,
              height: _trackHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    transparentPrimary,
                    AppColors.primary.withValues(alpha: 0.45),
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.45),
                    transparentPrimary,
                  ],
                  stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
