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
import 'widgets/home_carousel.dart';
import 'widgets/product_card.dart';

/// Home tab screen displaying dynamic storefront carousel, categories,
/// product search, and product grid from the API.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth > 900
        ? 4
        : screenWidth > 600
        ? 3
        : 2;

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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      logoUrl,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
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
              IconButton(
                onPressed: () {},
                icon: const Icon(AppIcons.notifications),
              ),
            ],
          );
        }),
      ),
      body: Obx(() {
        final carouselUrls = controller.carouselImageUrls;
        final categories = controller.categories;
        final items = controller.filteredItems;
        final showCategory = controller.showCategory;
        final showPrice = controller.showPrice;
        final activeCategory = controller.selectedCategory.value;
        final query = controller.searchQuery.value;
        final primaryFg = ThemeController.to.primaryForegroundColor;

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

                // ── Category Filter Chips ───────────────────────
                if (showCategory && categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 52,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final entry = categories[index];
                          final isSelected =
                              entry.key.toLowerCase() ==
                              activeCategory.toLowerCase();

                          return GestureDetector(
                            onTap: () => controller.selectCategory(entry.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    entry.key,
                                    style: GoogleFonts.lato(
                                      fontSize: 12.5,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: isSelected
                                          ? primaryFg
                                          : AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? primaryFg.withValues(alpha: 0.18)
                                          : AppColors.scaffoldBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${entry.value}',
                                      style: GoogleFonts.lato(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? primaryFg
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                // ── Search Products Bar ─────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: TextField(
                      controller: controller.searchController,
                      onChanged: controller.onSearchChanged,
                      style: GoogleFonts.lato(
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search products by name, category...',
                        hintStyle: GoogleFonts.lato(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          AppIcons.search,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                        suffixIcon: query.isNotEmpty
                            ? IconButton(
                                onPressed: controller.clearSearch,
                                icon: const Icon(
                                  AppIcons.close,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.borderLight,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.borderLight,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 1.4,
                          ),
                        ),
                      ),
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: showPrice ? 268 : 238,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = items[index];
                          return ProductCard(
                            item: item,
                            imageUrl: controller.itemImageUrl(item),
                            showPrice: showPrice,
                            quantity: controller.quantityFor(item),
                            onAdd: () => controller.incrementItem(item),
                            onRemove: () => controller.decrementItem(item),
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
