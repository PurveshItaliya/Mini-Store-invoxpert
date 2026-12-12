// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';

import 'home_controller.dart';
import 'product_detail_screen.dart';
import 'widgets/appbar_cart_button.dart';
import 'widgets/home_carousel.dart';
import 'widgets/product_card.dart';

/// Home tab screen displaying dynamic storefront carousel, categories,
/// product search, and product grid from the API.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 1),
        child: Obx(() {
          final logoUrl = controller.companyLogoUrl;
          final showName = controller.showCompanyName;
          final fgColor = ThemeController.to.foregroundColor;

          return CommonAppBar(
            title: showName ? controller.companyName : AppStrings.appName,
            titleWidget: Row(
              children: [
                if (logoUrl != null) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: 32,
                      maxWidth: showName ? 96 : 160,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        logoUrl,
                        height: 32,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                if (showName)
                  Expanded(
                    child: Text(
                      controller.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: fgColor,
                      ),
                    ),
                  ),
              ],
            ),
            actions: [
              if (controller.hasCategories) const AppBarCartButton(),
            ],
          );
        }),
      ),
      body: Obx(() {
        final carouselUrls = controller.carouselImageUrls;
        final items = controller.filteredItems;
        final showPrice = controller.showPrice;
        final query = controller.searchQuery.value;
        final gridColumns = controller.gridColumnCount.value;
        final crossAxisCount = screenWidth > 900 ? 4 : gridColumns;
        final isCompactGrid = crossAxisCount >= 3;

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.fetchStoreItems,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (controller.isLoading.value && controller.itemListModel == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                // ── Dynamic Carousel Banner ─────────────────────
                if (carouselUrls.isNotEmpty)
                  SliverToBoxAdapter(
                    child: HomeCarousel(
                      imageUrls: carouselUrls,
                      currentIndex: controller.currentCarouselIndex.value,
                      onPageChanged: controller.onCarouselPageChanged,
                    ),
                  ),

                // ── Search Products Bar + View Toggle ───────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.borderLight.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textDark.withValues(
                                    alpha: 0.07,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: controller.searchController,
                              onChanged: controller.onSearchChanged,
                              textAlignVertical: TextAlignVertical.center,
                              style: GoogleFonts.lato(
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Search products by name, category...',
                                hintStyle: GoogleFonts.lato(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                                prefixIcon: const Icon(
                                  AppIcons.search,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 38,
                                  minHeight: 40,
                                ),
                                suffixIcon: query.isNotEmpty
                                    ? IconButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: controller.clearSearch,
                                        icon: const Icon(
                                          AppIcons.close,
                                          size: 16,
                                          color: AppColors.textMuted,
                                        ),
                                      )
                                    : null,
                                suffixIconConstraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 40,
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: gridColumns == 2
                              ? 'Switch to 3-column view'
                              : 'Switch to 2-column view',
                          child: InkWell(
                            onTap: controller.toggleGridColumnCount,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderLight.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.textDark.withValues(
                                      alpha: 0.07,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                gridColumns == 3
                                    ? Icons.grid_view_rounded
                                    : Icons.view_module_rounded,
                                size: 19,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Product Grid / Empty State ──────────────────
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.store,
                              size: 44,
                              color: AppColors.textMuted.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No products found',
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try a different category or search keyword.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.lato(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: isCompactGrid ? 8 : 10,
                        mainAxisSpacing: isCompactGrid ? 8 : 10,
                        mainAxisExtent: isCompactGrid
                            ? (showPrice ? 202 : 166)
                            : (showPrice ? 238 : 202),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = items[index];
                          final imageUrls = controller.itemImageUrls(item);
                          return Obx(
                            () => ProductCard(
                              item: item,
                              imageUrls: imageUrls,
                              showPrice: showPrice,
                              isCompact: isCompactGrid,
                              quantity: controller.quantityFor(item),
                              onAdd: () => controller.incrementItem(item),
                              onRemove: () => controller.decrementItem(item),
                              onTap: () => Get.to(
                                () => ProductDetailScreen(
                                  item: item,
                                  imageUrls: imageUrls,
                                  showPrice: showPrice,
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: items.length,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }
}
