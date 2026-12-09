// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppPageTransition {
  AppPageTransition._();

  /// Custom transition configuration (can be extended if other routes require non-interactive customized transitions)
  static Widget fadeThrough(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }
}

class SlideUpWithScaleBackTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Entering page slides up from bottom
    final slideUp = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animation,
        curve: curve ?? Curves.easeInOut,
      ),
    );

    // Background page scales down slightly
    final scaleBack = Tween<double>(
      begin: 1.0,
      end: 0.94,
    ).animate(
      CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeInOut,
      ),
    );

    // Background page dims slightly
    final dimBack = Tween<double>(
      begin: 1.0,
      end: 0.8,
    ).animate(
      CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeInOut,
      ),
    );

    return SlideTransition(
      position: slideUp,
      child: ScaleTransition(
        scale: scaleBack,
        child: FadeTransition(
          opacity: dimBack,
          child: child,
        ),
      ),
    );
  }
}
