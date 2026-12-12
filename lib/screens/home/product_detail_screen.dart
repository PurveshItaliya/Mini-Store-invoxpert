// ignore_for_file: deprecated_member_use

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';
import 'package:mini_store_application/screens/home/widgets/appbar_cart_button.dart';
import 'package:mini_store_application/screens/view_card/view_card_screen.dart';

/// Product detail page displaying an auto-sliding multi-image gallery,
/// selectable thumbnail strip, pricing/stock status, and cart controls.
class ProductDetailScreen extends StatefulWidget {
  final ItemDetail item;
  final List<String> imageUrls;
  final bool showPrice;

  const ProductDetailScreen({
    super.key,
    required this.item,
    required this.imageUrls,
    required this.showPrice,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();
    final item = widget.item;
    final imageUrls = widget.imageUrls;
    final isInStock = item.balQty > 0;
    final hasMrpSavings = item.mrp > item.saleRateExcl;
    final savingsAmount = item.mrp - item.saleRateExcl;
    final categoryLabel = item.itemGroupName?.trim() ?? '';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: CommonAppBar(
        title: item.itemName,
        actions: const [AppBarCartButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Main Image Slider + Thumbnails ──────────────────
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textDark.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 290,
                          width: double.infinity,
                          color: AppColors.scaffoldBg,
                          child: imageUrls.isEmpty
                              ? Center(
                                  child: Icon(
                                    Icons.inventory_2_outlined,
                                    size: 56,
                                    color: AppColors.textMuted
                                        .withValues(alpha: 0.45),
                                  ),
                                )
                              : imageUrls.length == 1
                                  ? Image.network(
                                      imageUrls.first,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                          size: 48,
                                          color: AppColors.textMuted
                                              .withValues(alpha: 0.45),
                                        ),
                                      ),
                                    )
                                  : CarouselSlider.builder(
                                      carouselController: _carouselController,
                                      itemCount: imageUrls.length,
                                      itemBuilder: (context, index, _) {
                                        return SizedBox.expand(
                                          child: Image.network(
                                            imageUrls[index],
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) => Center(
                                              child: Icon(
                                                Icons.broken_image_outlined,
                                                size: 48,
                                                color: AppColors.textMuted
                                                    .withValues(alpha: 0.45),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      options: CarouselOptions(
                                        height: 290,
                                        viewportFraction: 1.0,
                                        enableInfiniteScroll: true,
                                        autoPlay: true,
                                        autoPlayInterval:
                                            const Duration(seconds: 3),
                                        autoPlayAnimationDuration:
                                            const Duration(milliseconds: 450),
                                        autoPlayCurve: Curves.easeOutCubic,
                                        onPageChanged: (index, _) {
                                          if (mounted) {
                                            setState(
                                              () =>
                                                  _selectedImageIndex = index,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                        ),
                      ),
                      if (imageUrls.length > 1)
                        Positioned(
                          bottom: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_selectedImageIndex + 1} / ${imageUrls.length}',
                              style: GoogleFonts.lato(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      if (!isInStock)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.toastErrorIcon,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'OUT OF STOCK',
                              style: GoogleFonts.lato(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (imageUrls.length > 1) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 54,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: imageUrls.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final isSelected = index == _selectedImageIndex;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedImageIndex = index);
                              _carouselController.animateToPage(index);
                            },
                            child: Obx(() {
                              final primary = ThemeController.to.primaryColor.value;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 54,
                                height: 54,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? primary
                                        : AppColors.borderLight,
                                    width: isSelected ? 2.0 : 1.0,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: Image.network(
                                    imageUrls[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 18,
                                      color: AppColors.textMuted
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Product Details Card ────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textDark.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Obx(() {
                final primary = ThemeController.to.primaryColor.value;
                final primaryLight = ThemeController.to.primaryLightColor;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (categoryLabel.isNotEmpty)
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                categoryLabel.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.lato(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: primary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isInStock
                                ? AppColors.toastSuccessBg
                                : AppColors.toastErrorBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isInStock
                                  ? AppColors.toastSuccessBorder
                                  : AppColors.toastErrorBorder,
                            ),
                          ),
                          child: Text(
                            isInStock
                                ? '• In Stock (${item.balQty})'
                                : '• Out of Stock',
                            style: GoogleFonts.lato(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isInStock
                                  ? const Color(0xFF15803D)
                                  : AppColors.toastErrorIcon,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.itemName,
                      style: GoogleFonts.lato(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                        height: 1.25,
                      ),
                    ),
                    if (widget.showPrice) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Text(
                            '₹${_formatPrice(item.saleRateExcl)}',
                            style: GoogleFonts.lato(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                          if (hasMrpSavings) ...[
                            Text(
                              '₹${_formatPrice(item.mrp)}',
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                color: AppColors.textMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.toastSuccessBg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: AppColors.toastSuccessBorder,
                                ),
                              ),
                              child: Text(
                                'Save ₹${_formatPrice(savingsAmount)}',
                                style: GoogleFonts.lato(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                    if (item.decription.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: AppColors.borderLight.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Description',
                        style: GoogleFonts.lato(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.decription.trim(),
                        style: GoogleFonts.lato(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                    ],
                    if (item.sku.trim().isNotEmpty ||
                        item.barcodeNo.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (item.sku.trim().isNotEmpty)
                            _buildMetaChip('SKU', item.sku.trim()),
                          if (item.barcodeNo.trim().isNotEmpty)
                            _buildMetaChip('Barcode', item.barcodeNo.trim()),
                        ],
                      ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: const Border(
              top: BorderSide(color: AppColors.borderLight),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.textDark.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Obx(() {
            final quantity = homeController.quantityFor(item);
            final primary = ThemeController.to.primaryColor.value;
            final primaryFg = ThemeController.to.primaryForegroundColor;
            final primaryLight = ThemeController.to.primaryLightColor;

            if (!isInStock) {
              return SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.scaffoldBg,
                    disabledBackgroundColor: AppColors.scaffoldBg,
                    disabledForegroundColor: AppColors.textMuted,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Out of Stock',
                    style: GoogleFonts.lato(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }

            if (quantity == 0) {
              return SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => homeController.incrementItem(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: primaryFg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    Icons.add_shopping_cart_rounded,
                    size: 19,
                    color: primaryFg,
                  ),
                  label: Text(
                    'Add to Cart',
                    style: GoogleFonts.lato(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: primaryFg,
                    ),
                  ),
                ),
              );
            }

            return Row(
              children: [
                Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: primaryLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildStepperButton(
                        icon: Icons.remove_rounded,
                        backgroundColor: primary,
                        foregroundColor: primaryFg,
                        onTap: () => homeController.decrementItem(item),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 34),
                        child: Text(
                          '$quantity',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.lato(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      _buildStepperButton(
                        icon: Icons.add_rounded,
                        backgroundColor: primary,
                        foregroundColor: primaryFg,
                        onTap: () => homeController.incrementItem(item),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Get.to(() => const ViewCardScreen()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: primaryFg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: Icon(
                        AppIcons.cartActive,
                        size: 18,
                        color: primaryFg,
                      ),
                      label: Text(
                        widget.showPrice
                            ? 'View Cart • ₹${_formatPrice(item.saleRateExcl * quantity)}'
                            : 'View Cart',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lato(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: primaryFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMetaChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: GoogleFonts.lato(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            TextSpan(
              text: value,
              style: GoogleFonts.lato(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required Color backgroundColor,
    required Color foregroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 19, color: foregroundColor),
        ),
      ),
    );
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

