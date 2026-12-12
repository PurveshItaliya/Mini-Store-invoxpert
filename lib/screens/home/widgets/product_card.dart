// ignore_for_file: deprecated_member_use

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';

/// Compact product grid card with floating image add/stepper action,
/// price/savings badge, and crisp typography.
class ProductCard extends StatelessWidget {
  final ItemDetail item;
  final List<String> imageUrls;
  final bool showPrice;
  final bool isCompact;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.item,
    required this.imageUrls,
    required this.showPrice,
    this.isCompact = false,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    this.onTap,
  });

  static const Color _dealGreen = Color(0xFF15803D);

  @override
  Widget build(BuildContext context) {
    final isInStock = item.balQty > 0;
    final categoryLabel = item.itemGroupName?.trim() ?? '';
    final subtitle = item.decription.trim().isNotEmpty
        ? item.decription.trim()
        : categoryLabel;
    final hasMrpSavings = item.mrp > item.saleRateExcl;
    final savingsAmount = item.mrp - item.saleRateExcl;
    final primaryFg = ThemeController.to.primaryForegroundColor;

    final imageHeight = isCompact ? 96.0 : 128.0;
    final btnSize = isCompact ? 28.0 : 32.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isCompact ? 6 : 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Product Image + Floating Add Button ───────────────
          SizedBox(
            height: imageHeight,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textDark.withValues(alpha: 0.04),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: imageUrls.isEmpty
                          ? const _ImagePlaceholder()
                          : imageUrls.length == 1
                              ? Image.network(
                                  imageUrls.first,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const _ImagePlaceholder(),
                                )
                              : _AutoSlideProductImages(imageUrls: imageUrls),
                    ),
                  ),
                ),
                if (!isInStock)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.toastErrorIcon,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'OUT OF STOCK',
                        style: GoogleFonts.lato(
                          fontSize: isCompact ? 8 : 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 5,
                  bottom: 5,
                  child: !isInStock
                      ? Container(
                          width: btnSize,
                          height: btnSize,
                          decoration: BoxDecoration(
                            color: AppColors.scaffoldBg.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: AppColors.borderLight,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.textDark.withValues(alpha: 0.08),
                                blurRadius: 4,
                                offset: const Offset(0, 1.5),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: isCompact ? 18 : 20,
                            color: AppColors.textMuted.withValues(alpha: 0.5),
                          ),
                        )
                      : quantity == 0
                          ? GestureDetector(
                              onTap: onAdd,
                              child: Container(
                                width: btnSize,
                                height: btnSize,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.textDark
                                          .withValues(alpha: 0.14),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: isCompact ? 18 : 20,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : Container(
                              height: btnSize,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: onRemove,
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isCompact ? 5 : 7,
                                      ),
                                      child: Icon(
                                        Icons.remove_rounded,
                                        size: isCompact ? 14 : 16,
                                        color: primaryFg,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$quantity',
                                    style: GoogleFonts.lato(
                                      fontSize: isCompact ? 11 : 12,
                                      fontWeight: FontWeight.w800,
                                      color: primaryFg,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: onAdd,
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isCompact ? 5 : 7,
                                      ),
                                      child: Icon(
                                        Icons.add_rounded,
                                        size: isCompact ? 14 : 16,
                                        color: primaryFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // ── Price + MRP + Savings ─────────────────────────────
          if (showPrice) ...[
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 6 : 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _dealGreen,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: _dealGreen.withValues(alpha: 0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: Text(
                    '₹${_formatPrice(item.saleRateExcl)}',
                    style: GoogleFonts.lato(
                      fontSize: isCompact ? 11 : 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                      height: 1.15,
                    ),
                  ),
                ),
                if (hasMrpSavings) ...[
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '₹${_formatPrice(item.mrp)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lato(
                        fontSize: isCompact ? 10 : 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (hasMrpSavings) ...[
              const SizedBox(height: 3),
              Text(
                '₹${_formatPrice(savingsAmount)} OFF',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.lato(
                  fontSize: isCompact ? 9.5 : 10.5,
                  fontWeight: FontWeight.w700,
                  color: _dealGreen,
                  height: 1.1,
                ),
              ),
            ],
            const SizedBox(height: 4),
          ],

          // ── Product Title ─────────────────────────────────────
          Text(
            item.itemName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.lato(
              fontSize: isCompact ? 11.5 : 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              height: 1.2,
            ),
          ),

          // ── Subtitle / Category ───────────────────────────────
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.lato(
                  fontSize: isCompact ? 10 : 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ],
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

class _AutoSlideProductImages extends StatefulWidget {
  final List<String> imageUrls;

  const _AutoSlideProductImages({required this.imageUrls});

  @override
  State<_AutoSlideProductImages> createState() =>
      _AutoSlideProductImagesState();
}

class _AutoSlideProductImagesState extends State<_AutoSlideProductImages> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CarouselSlider.builder(
            itemCount: widget.imageUrls.length,
            itemBuilder: (context, index, _) {
              return SizedBox.expand(
                child: Image.network(
                  widget.imageUrls[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _ImagePlaceholder(),
                ),
              );
            },
            options: CarouselOptions(
              height: double.infinity,
              viewportFraction: 1.0,
              enableInfiniteScroll: true,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 3),
              autoPlayAnimationDuration: const Duration(milliseconds: 450),
              autoPlayCurve: Curves.easeOutCubic,
              onPageChanged: (index, _) {
                if (mounted) {
                  setState(() => _activeIndex = index);
                }
              },
            ),
          ),
        ),
        Positioned(
          left: 6,
          bottom: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.imageUrls.length, (index) {
                final isActive = index == _activeIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  width: isActive ? 10 : 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.white
                        : AppColors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.inventory_2_outlined,
        size: 30,
        color: AppColors.textMuted.withValues(alpha: 0.45),
      ),
    );
  }
}
