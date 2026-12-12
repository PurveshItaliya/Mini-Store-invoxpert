import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/screens/main/main_controller.dart';
import 'package:mini_store_application/screens/selectCompany/model/company_model.dart';

import 'model/item_model.dart';

/// Controller for [HomeScreen].
///
/// Uses storefront data preloaded during [SplashScreen] and supports
/// fetching/refreshing from [ApiEndpoints.custidWiseItemList].
class HomeController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StoreService _storeService = StoreService.to;
  final ThemeController _themeController = ThemeController.to;

  final TextEditingController searchController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxInt currentCarouselIndex = 0.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxInt gridColumnCount = 2.obs;
  final RxMap<String, int> cartQuantities = <String, int>{}.obs;

  void toggleGridColumnCount() {
    gridColumnCount.value = gridColumnCount.value == 2 ? 3 : 2;
  }

  ItemListModel? get itemListModel => _storeService.itemListModel.value;
  CompanyModel? get selectedCompany => _storeService.selectedCompany.value;

  String get _effectiveCustId {
    final fromApi = itemListModel?.custId.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;
    final fromCompany = selectedCompany?.custId.trim() ?? '';
    return fromCompany.isNotEmpty ? fromCompany : 'T7U457';
  }

  String get _effectiveCompanyUkeyId {
    final fromApi = itemListModel?.companyDetails.companyUkeyId.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;
    final fromCompany = selectedCompany?.companyUkeyId.trim() ?? '';
    return fromCompany.isNotEmpty
        ? fromCompany
        : 'Hw2-gkcEZf45-r81-1769671542176';
  }

  String get _effectiveFinYear {
    final stored = _storeService.finYear.value.trim();
    if (stored.isNotEmpty) return stored;
    final now = DateTime.now();
    final startYear = now.month >= 4 ? now.year : now.year - 1;
    return '$startYear-${startYear + 1}';
  }

  @override
  void onInit() {
    super.onInit();
    if (itemListModel == null) {
      fetchStoreItems();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Fetches or refreshes storefront data from `CustidWiseItemList`.
  Future<void> fetchStoreItems() async {
    isLoading.value = true;
    try {
      final response = await _apiService.get<dynamic>(
        ApiEndpoints.custidWiseItemList,
        queryParameters: {
          'CustId': _effectiveCustId,
          'CompanyUkeyID': _effectiveCompanyUkeyId,
          'Finyear': _effectiveFinYear,
        },
        enableLogging: kDebugMode,
      );

      var loaded = false;
      if (response.isSuccess && response.data != null) {
        final rawData = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;

        if (rawData is Map<String, dynamic>) {
          final model = ItemListModel.fromJson(rawData);
          if (model.success) {
            _storeService.itemListModel.value = model;
            _applyThemeSetting(model.miniStoreSetting);
            currentCarouselIndex.value = 0;
            loaded = true;
          }
        }
      }

      if (!loaded) {
        _themeController.resetThemeColor();
        if (response.error != null) {
          CommonToast.error(message: response.error!.message);
        }
      }
    } catch (_) {
      _themeController.resetThemeColor();
    } finally {
      isLoading.value = false;
    }
  }

  void _applyThemeSetting(List<MiniStoreSetting> settings) {
    final themeSetting = settings.firstWhereOrNull(
      (s) => s.settingKey.trim().toLowerCase() == 'themesetting',
    );
    _themeController.setThemeColorFromHex(themeSetting?.settingValue);
  }

  bool _settingEnabled(String key, {bool fallback = true}) {
    final settings = itemListModel?.miniStoreSetting;
    if (settings == null || settings.isEmpty) return fallback;
    final entry = settings.firstWhereOrNull(
      (s) => s.settingKey.trim().toLowerCase() == key.toLowerCase(),
    );
    if (entry == null) return fallback;
    return entry.settingValue.trim().toLowerCase() == 'true';
  }

  bool get showLogo => _settingEnabled('LogoSetting');
  bool get showCompanyName => _settingEnabled('CompanyNameSetting');
  bool get showPrice => _settingEnabled('PriceSetting');
  bool get showCategory => _settingEnabled('CategorySetting');
  bool get hasCategories => showCategory && categories.length > 1;
  bool get showImages => _settingEnabled('ImageUpload');

  /// Uppercase company name from API `CompanyDetails.CompanyName`.
  String get companyName {
    final apiName = itemListModel?.companyDetails.companyName.trim() ?? '';
    if (apiName.isNotEmpty) return apiName.toUpperCase();

    final selectedName = selectedCompany?.companyName.trim() ?? '';
    if (selectedName.isNotEmpty) return selectedName.toUpperCase();

    return AppStrings.appName.toUpperCase();
  }

  /// Company logo URL from `CompanyDetails.Document` when `LogoSetting` is enabled.
  String? get companyLogoUrl {
    if (!showLogo) return null;
    final docs = itemListModel?.companyDetails.document ?? const [];
    final logoDoc = docs.firstWhereOrNull(
      (d) =>
          d.type.trim().toLowerCase() == 'logo' &&
          d.fileName.trim().isNotEmpty,
    );
    if (logoDoc == null) return null;
    return ApiEndpoints.companyDocumentUrl(
      custId: _effectiveCustId,
      companyUkeyId: _effectiveCompanyUkeyId,
      fileName: logoDoc.fileName.trim(),
    );
  }

  /// Carousel banner image URLs from API `Carousel`.
  List<String> get carouselImageUrls {
    if (!showImages) return const [];
    final list = itemListModel?.carousel ?? const [];
    return list
        .where(_isImageDocument)
        .map(
          (doc) => ApiEndpoints.carouselImageUrl(
            custId: _effectiveCustId,
            companyUkeyId: _effectiveCompanyUkeyId,
            fileName: doc.fileName.trim(),
          ),
        )
        .toList();
  }

  /// All active products from API `ItemDetails`.
  List<ItemDetail> get activeItems {
    final list = itemListModel?.itemDetails ?? const [];
    return list.where((item) => item.isActive).toList();
  }

  /// Category names paired with item counts (`All` first, followed by groups).
  List<MapEntry<String, int>> get categories {
    final items = activeItems;
    final counts = <String, int>{};
    for (final item in items) {
      final group = item.itemGroupName?.trim() ?? '';
      if (group.isEmpty) continue;
      counts[group] = (counts[group] ?? 0) + 1;
    }

    final sortedGroups = counts.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

    return [MapEntry('All', items.length), ...sortedGroups];
  }

  /// Active products filtered by search query (shows all products on Home).
  List<ItemDetail> get filteredItems {
    final query = searchQuery.value.trim().toLowerCase();

    return activeItems.where((item) {
      if (query.isNotEmpty) {
        final nameMatch = item.itemName.toLowerCase().contains(query);
        final groupMatch =
            (item.itemGroupName ?? '').toLowerCase().contains(query);
        final aliasMatch = item.alias.toLowerCase().contains(query);
        final barcodeMatch = item.barcodeNo.toLowerCase().contains(query);
        return nameMatch || groupMatch || aliasMatch || barcodeMatch;
      }

      return true;
    }).toList();
  }

  /// Resolves the primary image URL for [item], skipping video documents.
  String? itemImageUrl(ItemDetail item) {
    final urls = itemImageUrls(item);
    return urls.isNotEmpty ? urls.first : null;
  }

  /// Resolves all image URLs for [item], skipping video documents.
  List<String> itemImageUrls(ItemDetail item) {
    if (!showImages) return const [];
    return item.document
        .where(_isImageDocument)
        .map(
          (doc) => ApiEndpoints.itemImageUrl(
            custId: _effectiveCustId,
            companyUkeyId: _effectiveCompanyUkeyId,
            fileName: doc.fileName.trim(),
          ),
        )
        .toList();
  }

  bool _isImageDocument(Carousel doc) {
    final fileName = doc.fileName.trim();
    if (fileName.isEmpty) return false;
    final fileType = doc.fileType.trim().toLowerCase();
    if (fileType.contains('image')) return true;
    final lowerName = fileName.toLowerCase();
    return lowerName.endsWith('.png') ||
        lowerName.endsWith('.jpg') ||
        lowerName.endsWith('.jpeg') ||
        lowerName.endsWith('.webp') ||
        lowerName.endsWith('.jfif') ||
        lowerName.endsWith('.gif');
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void onCarouselPageChanged(int index) {
    currentCarouselIndex.value = index;
  }

  int quantityFor(ItemDetail item) => cartQuantities[item.itemUkeyId] ?? 0;

  /// Active cart items paired with their quantities.
  List<MapEntry<ItemDetail, int>> get cartItems {
    if (cartQuantities.isEmpty) return const [];
    final itemById = {for (final item in activeItems) item.itemUkeyId: item};
    final result = <MapEntry<ItemDetail, int>>[];
    for (final entry in cartQuantities.entries) {
      if (entry.value <= 0) continue;
      final item = itemById[entry.key];
      if (item != null) {
        result.add(MapEntry(item, entry.value));
      }
    }
    return result;
  }

  /// Total cart amount based on `saleRateExcl * quantity`.
  int get totalCartAmount => cartItems.fold<int>(
        0,
        (sum, entry) => sum + (entry.key.saleRateExcl * entry.value),
      );

  void incrementItem(ItemDetail item) {
    if (item.balQty <= 0) return;
    final current = quantityFor(item);
    if (current >= item.balQty) return;
    cartQuantities[item.itemUkeyId] = current + 1;
    _syncCartBadge();
  }

  void decrementItem(ItemDetail item) {
    final current = quantityFor(item);
    if (current <= 1) {
      cartQuantities.remove(item.itemUkeyId);
    } else {
      cartQuantities[item.itemUkeyId] = current - 1;
    }
    _syncCartBadge();
  }

  void removeItemFromCart(ItemDetail item) {
    cartQuantities.remove(item.itemUkeyId);
    _syncCartBadge();
  }

  void clearCart() {
    cartQuantities.clear();
    _syncCartBadge();
  }

  void _syncCartBadge() {
    if (!Get.isRegistered<MainController>()) return;
    final total = cartQuantities.values.fold<int>(0, (sum, q) => sum + q);
    final mainController = Get.find<MainController>();
    mainController.cardItemCount.value = total;
    mainController.cardTotalAmount.value = totalCartAmount;
  }
}
