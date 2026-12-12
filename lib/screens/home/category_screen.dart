// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';
import 'package:mini_store_application/screens/home/product_detail_screen.dart';
import 'package:mini_store_application/screens/home/widgets/appbar_cart_button.dart';
import 'package:mini_store_application/screens/home/widgets/product_card.dart';

/// Category tab screen with a vertical scrollable category rail on the left
/// (excluding "All", defaulting to the first category) and a 2-column
/// category-filtered product grid on the right.
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String? _selectedCategory;
  String _priceSort = 'none'; // 'none', 'low_to_high', 'high_to_low'
  String _quickRange = 'all'; // 'all', 'under_500', '500_1000', 'above_1000', 'custom'
  RangeValues? _customRange;

  bool get _hasActiveFilter => _priceSort != 'none' || _quickRange != 'all';

  void _resetFilters() {
    setState(() {
      _priceSort = 'none';
      _quickRange = 'all';
      _customRange = null;
    });
  }

  List<ItemDetail> _applyPriceFilters(List<ItemDetail> items) {
    var result = items.where((item) {
      final price = item.saleRateExcl;
      switch (_quickRange) {
        case 'under_500':
          return price < 500;
        case '500_1000':
          return price >= 500 && price <= 1000;
        case 'above_1000':
          return price > 1000;
        case 'custom':
          if (_customRange == null) return true;
          return price >= _customRange!.start.round() &&
              price <= _customRange!.end.round();
        default:
          return true;
      }
    }).toList();

    if (_priceSort == 'low_to_high') {
      result.sort((a, b) => a.saleRateExcl.compareTo(b.saleRateExcl));
    } else if (_priceSort == 'high_to_low') {
      result.sort((a, b) => b.saleRateExcl.compareTo(a.saleRateExcl));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(
        title: AppStrings.navCategory,
        actions: [AppBarCartButton()],
      ),
      body: Obx(() {
        final categoryEntries = controller.categories
            .where((e) => e.key.toLowerCase() != 'all')
            .toList();

        if (categoryEntries.isEmpty) {
          return Center(
            child: Text(
              'No categories available',
              style: GoogleFonts.lato(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          );
        }

        // Default to the 1st category if none selected or if it disappeared.
        final activeCategory = categoryEntries.any(
          (e) => e.key.toLowerCase() == (_selectedCategory ?? '').toLowerCase(),
        )
            ? _selectedCategory!
            : categoryEntries.first.key;

        final categoryItems = controller.activeItems.where((item) {
          final group = item.itemGroupName?.trim() ?? '';
          return group.toLowerCase() == activeCategory.toLowerCase();
        }).toList();

        final showPrice = controller.showPrice;
        final filteredItems =
            showPrice ? _applyPriceFilters(categoryItems) : categoryItems;
        final primary = ThemeController.to.primaryColor.value;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Left Vertical Scrollable Category Tab Bar ────────
            Container(
              width: 90,
              decoration: const BoxDecoration(
                color: AppColors.scaffoldBg,
                border: Border(
                  right: BorderSide(color: AppColors.borderLight),
                ),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 6, bottom: 100),
                itemCount: categoryEntries.length,
                itemBuilder: (context, index) {
                  final entry = categoryEntries[index];
                  final isSelected =
                      entry.key.toLowerCase() == activeCategory.toLowerCase();
                  final firstImageUrl = _firstCategoryImageUrl(
                    controller,
                    entry.key,
                  );

                  return InkWell(
                    onTap: () => setState(() {
                      _selectedCategory = entry.key;
                      if (_quickRange == 'custom') {
                        _quickRange = 'all';
                        _customRange = null;
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.transparent,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.borderLight.withValues(alpha: 0.45),
                            width: 0.6,
                          ),
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          if (isSelected)
                            Positioned(
                              left: -6,
                              top: 6,
                              bottom: 6,
                              child: Container(
                                width: 3.5,
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: const BorderRadius.horizontal(
                                    right: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 46,
                                  height: 46,
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? primary
                                          : AppColors.borderLight,
                                      width: isSelected ? 1.6 : 1.0,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: AppColors.textDark
                                                  .withValues(alpha: 0.08),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: firstImageUrl != null
                                        ? Image.network(
                                            firstImageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                _CategoryFallbackThumb(
                                              label: entry.key,
                                              isSelected: isSelected,
                                              primary: primary,
                                            ),
                                          )
                                        : _CategoryFallbackThumb(
                                            label: entry.key,
                                            isSelected: isSelected,
                                            primary: primary,
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  entry.key,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.lato(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.textDark
                                        : AppColors.textMuted,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── Right Category-Wise 2-Column Product Grid ─────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.borderLight.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            activeCategory,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.lato(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${filteredItems.length} ${filteredItems.length == 1 ? 'item' : 'items'}',
                          style: GoogleFonts.lato(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (showPrice) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _openPriceFilterSheet(
                              context,
                              categoryItems,
                              primary,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _hasActiveFilter
                                    ? primary.withValues(alpha: 0.12)
                                    : AppColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _hasActiveFilter
                                      ? primary
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 14,
                                    color: _hasActiveFilter
                                        ? primary
                                        : AppColors.textDark,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Filter',
                                    style: GoogleFonts.lato(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _hasActiveFilter
                                          ? primary
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showPrice && categoryItems.isNotEmpty)
                    Container(
                      height: 40,
                      width: double.infinity,
                      color: AppColors.white,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                        children: [
                          _FilterChipItem(
                            label: 'Low → High',
                            isSelected: _priceSort == 'low_to_high',
                            primary: primary,
                            onTap: () => setState(() {
                              _priceSort = _priceSort == 'low_to_high'
                                  ? 'none'
                                  : 'low_to_high';
                            }),
                          ),
                          const SizedBox(width: 6),
                          _FilterChipItem(
                            label: 'High → Low',
                            isSelected: _priceSort == 'high_to_low',
                            primary: primary,
                            onTap: () => setState(() {
                              _priceSort = _priceSort == 'high_to_low'
                                  ? 'none'
                                  : 'high_to_low';
                            }),
                          ),
                          const SizedBox(width: 6),
                          _FilterChipItem(
                            label: 'Under ₹500',
                            isSelected: _quickRange == 'under_500',
                            primary: primary,
                            onTap: () => setState(() {
                              _quickRange = _quickRange == 'under_500'
                                  ? 'all'
                                  : 'under_500';
                              _customRange = null;
                            }),
                          ),
                          const SizedBox(width: 6),
                          _FilterChipItem(
                            label: '₹500 - ₹1,000',
                            isSelected: _quickRange == '500_1000',
                            primary: primary,
                            onTap: () => setState(() {
                              _quickRange = _quickRange == '500_1000'
                                  ? 'all'
                                  : '500_1000';
                              _customRange = null;
                            }),
                          ),
                          const SizedBox(width: 6),
                          _FilterChipItem(
                            label: '₹1,000+',
                            isSelected: _quickRange == 'above_1000',
                            primary: primary,
                            onTap: () => setState(() {
                              _quickRange = _quickRange == 'above_1000'
                                  ? 'all'
                                  : 'above_1000';
                              _customRange = null;
                            }),
                          ),
                          if (_hasActiveFilter) ...[
                            const SizedBox(width: 6),
                            _FilterChipItem(
                              label: 'Clear',
                              isSelected: false,
                              primary: AppColors.toastErrorIcon,
                              isDestructive: true,
                              onTap: _resetFilters,
                            ),
                          ],
                        ],
                      ),
                    ),
                  Expanded(
                    child: filteredItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.store,
                                  size: 40,
                                  color: AppColors.textMuted
                                      .withValues(alpha: 0.45),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _hasActiveFilter
                                      ? 'No products match this price filter'
                                      : 'No products in this category',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.lato(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                if (_hasActiveFilter) ...[
                                  const SizedBox(height: 10),
                                  TextButton(
                                    onPressed: _resetFilters,
                                    child: Text(
                                      'Reset Filters',
                                      style: GoogleFonts.lato(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            color: primary,
                            onRefresh: controller.fetchStoreItems,
                            child: GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                10,
                                10,
                                10,
                                100,
                              ),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                mainAxisExtent: showPrice ? 204 : 168,
                              ),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                final imageUrls =
                                    controller.itemImageUrls(item);
                                return Obx(
                                  () => ProductCard(
                                    item: item,
                                    imageUrls: imageUrls,
                                    showPrice: showPrice,
                                    isCompact: true,
                                    quantity: controller.quantityFor(item),
                                    onAdd: () =>
                                        controller.incrementItem(item),
                                    onRemove: () =>
                                        controller.decrementItem(item),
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
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  void _openPriceFilterSheet(
    BuildContext context,
    List<ItemDetail> categoryItems,
    Color primary,
  ) {
    final prices = categoryItems.map((e) => e.saleRateExcl).toList();
    final minPrice = prices.isEmpty
        ? 0.0
        : prices.reduce((a, b) => a < b ? a : b).toDouble();
    final maxPrice = prices.isEmpty
        ? 1000.0
        : prices.reduce((a, b) => a > b ? a : b).toDouble();
    final hasRange = maxPrice > minPrice;

    var tempSort = _priceSort;
    var tempQuick = _quickRange;
    var tempRange = _customRange ?? RangeValues(minPrice, maxPrice);
    if (tempRange.start < minPrice || tempRange.end > maxPrice) {
      tempRange = RangeValues(minPrice, maxPrice);
    }

    final primaryFg = ThemeController.to.primaryForegroundColor;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Price & Amount Filter',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSort = 'none';
                              tempQuick = 'all';
                              tempRange = RangeValues(minPrice, maxPrice);
                            });
                          },
                          child: Text(
                            'Reset',
                            style: GoogleFonts.lato(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sort by Price',
                      style: GoogleFonts.lato(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipItem(
                          label: 'Default',
                          isSelected: tempSort == 'none',
                          primary: primary,
                          onTap: () => setSheetState(() => tempSort = 'none'),
                        ),
                        _FilterChipItem(
                          label: 'Low to High',
                          isSelected: tempSort == 'low_to_high',
                          primary: primary,
                          onTap: () =>
                              setSheetState(() => tempSort = 'low_to_high'),
                        ),
                        _FilterChipItem(
                          label: 'High to Low',
                          isSelected: tempSort == 'high_to_low',
                          primary: primary,
                          onTap: () =>
                              setSheetState(() => tempSort = 'high_to_low'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Amount Range',
                      style: GoogleFonts.lato(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterChipItem(
                          label: 'All',
                          isSelected: tempQuick == 'all',
                          primary: primary,
                          onTap: () => setSheetState(() {
                            tempQuick = 'all';
                            tempRange = RangeValues(minPrice, maxPrice);
                          }),
                        ),
                        _FilterChipItem(
                          label: 'Under ₹500',
                          isSelected: tempQuick == 'under_500',
                          primary: primary,
                          onTap: () =>
                              setSheetState(() => tempQuick = 'under_500'),
                        ),
                        _FilterChipItem(
                          label: '₹500 - ₹1,000',
                          isSelected: tempQuick == '500_1000',
                          primary: primary,
                          onTap: () =>
                              setSheetState(() => tempQuick = '500_1000'),
                        ),
                        _FilterChipItem(
                          label: 'Above ₹1,000',
                          isSelected: tempQuick == 'above_1000',
                          primary: primary,
                          onTap: () =>
                              setSheetState(() => tempQuick = 'above_1000'),
                        ),
                      ],
                    ),
                    if (hasRange) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Custom Range',
                            style: GoogleFonts.lato(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            '₹${tempRange.start.round()} - ₹${tempRange.end.round()}',
                            style: GoogleFonts.lato(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      RangeSlider(
                        values: tempRange,
                        min: minPrice,
                        max: maxPrice,
                        activeColor: primary,
                        inactiveColor: primary.withValues(alpha: 0.2),
                        onChanged: (values) {
                          setSheetState(() {
                            tempRange = values;
                            tempQuick = 'custom';
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _priceSort = tempSort;
                            _quickRange = tempQuick;
                            _customRange =
                                tempQuick == 'custom' ? tempRange : null;
                          });
                          Navigator.pop(sheetContext);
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
                          'Apply Filter',
                          style: GoogleFonts.lato(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String? _firstCategoryImageUrl(HomeController controller, String category) {
    for (final item in controller.activeItems) {
      final group = item.itemGroupName?.trim() ?? '';
      if (group.toLowerCase() != category.toLowerCase()) continue;
      final url = controller.itemImageUrl(item);
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color primary;
  final bool isDestructive;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.primary,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withValues(alpha: 0.12)
              : isDestructive
                  ? AppColors.toastErrorBg
                  : AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? primary
                : isDestructive
                    ? AppColors.toastErrorBorder
                    : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? primary
                : isDestructive
                    ? AppColors.toastErrorIcon
                    : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}

class _CategoryFallbackThumb extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color primary;

  const _CategoryFallbackThumb({
    required this.label,
    required this.isSelected,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBg,
      alignment: Alignment.center,
      child: Text(
        label.isNotEmpty ? label.characters.first.toUpperCase() : '#',
        style: GoogleFonts.lato(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: isSelected ? primary : AppColors.textMuted,
        ),
      ),
    );
  }
}
