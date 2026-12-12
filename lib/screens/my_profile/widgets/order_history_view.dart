// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/screens/my_profile/model/profile_models.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';

/// Standalone Order History screen accessible from Profile and after placing an order.
class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyProfileController>();
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: AppStrings.navMyOrder),
      body: Obx(() {
        final primary = ThemeController.to.primaryColor.value;
        return RefreshIndicator(
          color: primary,
          onRefresh: controller.fetchOrderHistory,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: OrderHistoryView(
              orders: controller.orders.toList(),
              isLoading: controller.isLoadingOrders.value,
              primary: primary,
              onRefresh: controller.fetchOrderHistory,
            ),
          ),
        );
      }),
    );
  }
}

/// Displays the authenticated customer's order history fetched from
/// `TransactionRegisterList`.
class OrderHistoryView extends StatelessWidget {
  final List<OrderHistoryItem> orders;
  final bool isLoading;
  final Color primary;
  final VoidCallback onRefresh;

  const OrderHistoryView({
    super.key,
    required this.orders,
    required this.isLoading,
    required this.primary,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Center(
          child: CircularProgressIndicator(color: primary, strokeWidth: 2.4),
        ),
      );
    }

    if (orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(
              AppIcons.orderInactive,
              size: 40,
              color: AppColors.textMuted.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 10),
            Text(
              'No Orders Yet',
              style: GoogleFonts.lato(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your placed orders will appear here.',
              style: GoogleFonts.lato(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRefresh,
              icon: Icon(Icons.refresh_rounded, size: 16, color: primary),
              label: Text(
                'Refresh',
                style: GoogleFonts.lato(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Orders (${orders.length})',
              style: GoogleFonts.lato(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            IconButton(
              onPressed: isLoading ? null : onRefresh,
              icon: isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primary,
                      ),
                    )
                  : Icon(Icons.refresh_rounded, size: 20, color: primary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...orders.map((order) => _OrderCard(order: order, primary: primary)),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderHistoryItem order;
  final Color primary;

  const _OrderCard({required this.order, required this.primary});

  @override
  Widget build(BuildContext context) {
    final isPending = order.trnStatus.toLowerCase() == 'pending';
    final statusBg = isPending
        ? AppColors.toastWarningBg
        : AppColors.toastSuccessBg;
    final statusBorder = isPending
        ? AppColors.toastWarningBorder
        : AppColors.toastSuccessBorder;
    final statusColor = isPending
        ? AppColors.toastWarningIcon
        : const Color(0xFF15803D);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${order.voucherNo}',
                style: GoogleFonts.lato(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: statusBorder),
                ),
                child: Text(
                  order.trnStatus,
                  style: GoogleFonts.lato(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(order.voucherDate),
                style: GoogleFonts.lato(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                'Qty: ${_formatQty(order.totalQty)}',
                style: GoogleFonts.lato(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: AppColors.borderLight.withValues(alpha: 0.8)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Taxable: ₹${order.totTaxableAmt}  •  GST: ₹${order.totGstAmt}',
                style: GoogleFonts.lato(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '₹${order.totNetAmt}',
                style: GoogleFonts.lato(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: primary,
                ),
              ),
            ],
          ),
          if (order.remarks.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Remarks: ${order.remarks}',
              style: GoogleFonts.lato(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
  }

  String _formatQty(String raw) {
    final numVal = double.tryParse(raw);
    if (numVal == null) return raw;
    if (numVal == numVal.roundToDouble()) return '${numVal.toInt()}';
    return numVal.toStringAsFixed(2);
  }
}

