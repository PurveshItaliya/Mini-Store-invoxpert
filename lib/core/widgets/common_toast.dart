// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_icons.dart';
import '../constants/app_strings.dart';

/// The 4 standard toast types supported across the application.
enum ToastType {
  success,
  info,
  warning,
  error;

  String get defaultTitle {
    switch (this) {
      case ToastType.success:
        return AppStrings.congratulations;
      case ToastType.info:
        return AppStrings.didYouKnow;
      case ToastType.warning:
        return AppStrings.warning;
      case ToastType.error:
        return AppStrings.somethingWentWrong;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ToastType.success:
        return AppColors.toastSuccessBg;
      case ToastType.info:
        return AppColors.toastInfoBg;
      case ToastType.warning:
        return AppColors.toastWarningBg;
      case ToastType.error:
        return AppColors.toastErrorBg;
    }
  }

  Color get borderColor {
    switch (this) {
      case ToastType.success:
        return AppColors.toastSuccessBorder;
      case ToastType.info:
        return AppColors.toastInfoBorder;
      case ToastType.warning:
        return AppColors.toastWarningBorder;
      case ToastType.error:
        return AppColors.toastErrorBorder;
    }
  }

  Color get iconColor {
    switch (this) {
      case ToastType.success:
        return AppColors.toastSuccessIcon;
      case ToastType.info:
        return AppColors.toastInfoIcon;
      case ToastType.warning:
        return AppColors.toastWarningIcon;
      case ToastType.error:
        return AppColors.toastErrorIcon;
    }
  }

  IconData get iconData {
    switch (this) {
      case ToastType.success:
        return AppIcons.check;
      case ToastType.info:
        return AppIcons.lightbulb;
      case ToastType.warning:
        return AppIcons.priorityHigh;
      case ToastType.error:
        return AppIcons.close;
    }
  }
}

/// Centralized, reusable toast service displayed at the top of the screen.
///
/// Designed to match the modern pill cards with colored circle icons,
/// custom titles, messages, optional action links, and close dismiss buttons.
class CommonToast {
  CommonToast._();

  /// Primary display method.
  static void show({
    required ToastType type,
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionTap,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    final effectiveTitle =
        title ??
        (message.trim().isNotEmpty ? message.trim() : type.defaultTitle);

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.transparent,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.zero,
      duration: duration,
      animationDuration: const Duration(milliseconds: 320),
      snackStyle: SnackStyle.FLOATING,
      isDismissible: true,
      messageText: _ToastCard(
        type: type,
        title: effectiveTitle,
        message: message,
        actionLabel: actionLabel,
        onActionTap: onActionTap,
        onClose: () => Get.closeCurrentSnackbar(),
      ),
    );
  }

  /// Success toast (Green pastel with checkmark icon)
  static void success({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      type: ToastType.success,
      title: title,
      message: message,
      duration: duration,
    );
  }

  /// Info toast (Blue pastel with lightbulb icon)
  static void info({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionTap,
  }) {
    show(
      type: ToastType.info,
      title: title,
      message: message,
      duration: duration,
      actionLabel: actionLabel,
      onActionTap: onActionTap,
    );
  }

  /// Warning toast (Amber pastel with exclamation icon)
  static void warning({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      type: ToastType.warning,
      title: title,
      message: message,
      duration: duration,
    );
  }

  /// Error toast (Red pastel with close cross icon)
  static void error({
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onActionTap,
  }) {
    show(
      type: ToastType.error,
      title: title,
      message: message,
      duration: duration,
      actionLabel: actionLabel,
      onActionTap: onActionTap,
    );
  }
}

/// The visual presentation card for toast notifications.
class _ToastCard extends StatelessWidget {
  final ToastType type;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final VoidCallback onClose;

  const _ToastCard({
    required this.type,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onActionTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final bool showSubtitle =
        message.trim().isNotEmpty &&
        message.trim().toLowerCase() != title.trim().toLowerCase();
    final bool hasAction = actionLabel != null && actionLabel!.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: type.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: type.borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: type.iconColor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: (showSubtitle || hasAction)
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          // Left Circle Icon
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: type.iconColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(type.iconData, size: 18, color: AppColors.white),
            ),
          ),
          const SizedBox(width: 12),

          // Title & Message Column
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.lato(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (showSubtitle || hasAction) ...[
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        children: [
                          if (showSubtitle)
                            TextSpan(
                              text: message,
                              style: GoogleFonts.lato(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textMuted,
                                height: 1.35,
                              ),
                            ),
                          if (hasAction) ...[
                            if (showSubtitle) const TextSpan(text: ' '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: GestureDetector(
                                onTap: onActionTap,
                                child: Text(
                                  actionLabel!,
                                  style: GoogleFonts.lato(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Right '✕' Close Button
          GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                AppIcons.close,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
