import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';

import '../../routes/app_routes.dart';

/// Splash controller that displays the selected company name and preloads
/// storefront items and dynamic theme settings before routing to [AppRoutes.main].
class SplashController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final StoreService _storeService = StoreService.to;
  final ThemeController _themeController = ThemeController.to;

  final RxBool isLoading = true.obs;

  String get companyName =>
      _storeService.selectedCompany.value?.companyName ?? '';

  @override
  void onReady() {
    super.onReady();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    isLoading.value = true;
    final company = _storeService.selectedCompany.value;
    final finYear = _storeService.finYear.value;

    if (company == null) {
      isLoading.value = false;
      _themeController.resetThemeColor();
      Get.offAllNamed(AppRoutes.selectCompany);
      return;
    }

    try {
      final response = await _apiService.get<dynamic>(
        ApiEndpoints.custidWiseItemList,
        queryParameters: {
          'CustId': company.custId,
          'CompanyUkeyID': company.companyUkeyId,
          'Finyear': finYear,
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

    Get.offAllNamed(AppRoutes.main);
  }

  void _applyThemeSetting(List<MiniStoreSetting> settings) {
    final themeSetting = settings.firstWhereOrNull(
      (s) => s.settingKey.trim().toLowerCase() == 'themesetting',
    );
    _themeController.setThemeColorFromHex(themeSetting?.settingValue);
  }
}
