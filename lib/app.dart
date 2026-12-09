// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';

import 'core/constants/app_strings.dart';
import 'routes/app_pages.dart';

/// Root application widget — configured statically with Light Theme.
class MiniStoreApp extends StatelessWidget {
  const MiniStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // ── TextTheme Identity ──────────────────────────────────
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,

      // ── Navigation ────────────────────────────────────
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.downToUp,
      transitionDuration: const Duration(milliseconds: 300),

      // ── Theme ─────────────────────────────────────────
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.lato().fontFamily,
        textTheme: TextTheme(
          bodyLarge: GoogleFonts.lato(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
          bodyMedium: GoogleFonts.lato(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
          bodySmall: GoogleFonts.lato(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.black,
          ),
          displayLarge: GoogleFonts.lato(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
          displayMedium: GoogleFonts.lato(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
          displaySmall: GoogleFonts.lato(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          ),
          headlineLarge: GoogleFonts.lato(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          headlineMedium: GoogleFonts.lato(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          headlineSmall: GoogleFonts.lato(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          labelLarge: GoogleFonts.lato(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          labelMedium: GoogleFonts.lato(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          labelSmall: GoogleFonts.lato(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          titleLarge: GoogleFonts.lato(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          titleMedium: GoogleFonts.lato(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          titleSmall: GoogleFonts.lato(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
        ),
      ),

      // ── Builder ───────────────────────────────────────
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.15,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
