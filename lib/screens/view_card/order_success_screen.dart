// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/screens/main/main_controller.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';
import 'package:mini_store_application/screens/my_profile/widgets/order_history_view.dart';

/// Confirmation screen shown after an order is successfully placed.
class OrderSuccessScreen extends StatelessWidget {
  final String voucherNo;
  final double netAmount;
  final int totalQty;

  const OrderSuccessScreen({
    super.key,
    required this.voucherNo,
    required this.netAmount,
    required this.totalQty,
  });

  @override
  Widget build(BuildContext context) {
    final primary = ThemeController.to.primaryColor.value;
    final primaryFg = ThemeController.to.primaryForegroundColor;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: 'Order Confirmed'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.borderLight),
              boxShadow: [
                BoxShadow(
                  color: AppColors.textDark.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.toastSuccessBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.toastSuccessBorder,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 42,
                    color: Color(0xFF15803D),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Order Placed Successfully!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Thank you for your order. Your sales order has been recorded.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      _SummaryRow(label: 'Order No.', value: '#$voucherNo'),
                      const SizedBox(height: 6),
                      _SummaryRow(label: 'Total Qty', value: '$totalQty'),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Net Amount',
                        value: '₹${netAmount.toStringAsFixed(2)}',
                        highlightColor: primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (Get.isRegistered<MyProfileController>()) {
                        Get.find<MyProfileController>().fetchOrderHistory();
                      }
                      Get.off(() => const OrderHistoryPage());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: Text(
                      'View My Orders',
                      style: GoogleFonts.lato(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Get.until((route) => route.isFirst);
                    if (Get.isRegistered<MainController>()) {
                      Get.find<MainController>().goToHome();
                    }
                  },
                  child: Text(
                    'Back to Shop',
                    style: GoogleFonts.lato(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? highlightColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.lato(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: highlightColor ?? AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

