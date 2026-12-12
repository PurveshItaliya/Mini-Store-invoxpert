// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/services/auth_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';
import 'package:mini_store_application/screens/main/main_controller.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';
import 'package:mini_store_application/screens/my_profile/widgets/auth_dialogs.dart';
import 'package:mini_store_application/screens/view_card/checkout_screen.dart';

import 'view_card_controller.dart';

/// View Card tab screen displaying selected items and bill summary.
class ViewCardScreen extends GetView<ViewCardController> {
  const ViewCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: AppStrings.navViewCard),
      body: Obx(() {
        final entries = homeController.cartItems;
        final totalQty = entries.fold<int>(0, (s, e) => s + e.value);
        final totalAmount = homeController.totalCartAmount;
        final showPrice = homeController.showPrice;
        final primary = ThemeController.to.primaryColor.value;
        final primaryLight = ThemeController.to.primaryLightColor;
        final primaryFg = ThemeController.to.primaryForegroundColor;

        if (entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      AppIcons.addShoppingCart,
                      size: 34,
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your Cart is Empty',
                    style: GoogleFonts.lato(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add items from Home to review them here.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Get.back();
                      } else if (Get.isRegistered<MainController>()) {
                        Get.find<MainController>().goToHome();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Explore Store',
                      style: GoogleFonts.lato(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final isPushedRoute = Navigator.canPop(context);

        return Column(
          children: [
            // ── Cart Summary Sub-Header ──────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              color: AppColors.white,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AppIcons.cartActive,
                      size: 18,
                      color: primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Shopping Cart',
                          style: GoogleFonts.lato(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          '$totalQty ${totalQty == 1 ? 'item' : 'items'} • ${entries.length} ${entries.length == 1 ? 'product' : 'products'}',
                          style: GoogleFonts.lato(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.borderLight),

            // ── Cart Item Cards ─────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  14,
                  12,
                  14,
                  isPushedRoute ? 16 : 92,
                ),
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _CartItemCard(
                    item: entry.key,
                    quantity: entry.value,
                    imageUrl: homeController.itemImageUrl(entry.key),
                    showPrice: showPrice,
                    primary: primary,
                    primaryLight: primaryLight,
                    onIncrement: () => homeController.incrementItem(entry.key),
                    onDecrement: () => homeController.decrementItem(entry.key),
                    onRemove: () =>
                        homeController.removeItemFromCart(entry.key),
                  );
                },
              ),
            ),

            // ── Bill Summary Bottom Card ────────────────────────
            SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  isPushedRoute ? 12 : 80,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: const Border(
                    top: BorderSide(color: AppColors.borderLight),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textDark.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'BILL SUMMARY',
                      style: GoogleFonts.lato(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Items ($totalQty)',
                          style: GoogleFonts.lato(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (showPrice)
                          Text(
                            '₹${_formatPrice(totalAmount)}',
                            style: GoogleFonts.lato(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                      ],
                    ),
                    if (showPrice) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: GoogleFonts.lato(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '₹${_formatPrice(totalAmount)}',
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (!AuthService.to.isLoggedIn) {
                                  final profileCtrl =
                                      Get.find<MyProfileController>();
                                  final loggedIn =
                                      await AuthDialogs.showSignIn(
                                    context,
                                    profileCtrl,
                                  );
                                  if (!loggedIn) return;
                                }
                                Get.to(() => const CheckoutScreen());
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: primaryFg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Proceed to Checkout',
                                style: GoogleFonts.lato(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: homeController.clearCart,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.toastErrorIcon,
                              side: const BorderSide(
                                color: AppColors.toastErrorBorder,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: Text(
                              'Clear',
                              style: GoogleFonts.lato(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final ItemDetail item;
  final int quantity;
  final String? imageUrl;
  final bool showPrice;
  final Color primary;
  final Color primaryLight;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.quantity,
    required this.imageUrl,
    required this.showPrice,
    required this.primary,
    required this.primaryLight,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final categoryLabel = item.itemGroupName?.trim() ?? '';
    final lineTotal = item.saleRateExcl * quantity;

    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 66,
              height: 66,
              color: AppColors.scaffoldBg,
              child: imageUrl != null
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.textMuted.withValues(alpha: 0.5),
                      ),
                    )
                  : Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (categoryLabel.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      categoryLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lato(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  item.itemName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lato(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                if (showPrice) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '₹${_formatPrice(item.saleRateExcl)}',
                        style: GoogleFonts.lato(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Text(
                          'x $quantity',
                          style: GoogleFonts.lato(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (showPrice)
                      Expanded(
                        child: Text(
                          'Total: ₹${_formatPrice(lineTotal)}',
                          style: GoogleFonts.lato(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: primary,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: primaryLight.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: onDecrement,
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              width: 30,
                              height: 32,
                              child: Icon(
                                quantity <= 1
                                    ? Icons.delete_outline_rounded
                                    : Icons.remove_rounded,
                                size: 15,
                                color: primary,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '$quantity',
                              style: GoogleFonts.lato(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: onIncrement,
                            borderRadius: BorderRadius.circular(999),
                            child: SizedBox(
                              width: 30,
                              height: 32,
                              child: Icon(
                                Icons.add_rounded,
                                size: 15,
                                color: primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: onRemove,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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
