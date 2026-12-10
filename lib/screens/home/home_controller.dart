import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';

import 'model/item_model.dart';

/// Controller for [HomeScreen].
class HomeController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final ThemeController _themeController = ThemeController.to;

  final RxBool isLoading = false.obs;
  final Rxn<ItemListModel> itemListModel = Rxn<ItemListModel>();

  @override
  void onInit() {
    super.onInit();
    fetchStoreItems();
  }

  /// Fetches storefront items and updates global MiniStore theme settings.
  Future<void> fetchStoreItems() async {
    isLoading.value = true;
    try {
      final response = await _apiService.get<dynamic>(
        ApiEndpoints.custidWiseItemList,
        queryParameters: const {
          'CustId': 'T7U457',
          'CompanyUkeyID': 'Hw2-gkcEZf45-r81-1769671542176',
          'Finyear': '2026-2027',
        },
        enableLogging: kDebugMode,
      );

      if (response.isSuccess && response.data != null) {
        final rawData = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;

        if (rawData is Map<String, dynamic>) {
          final model = ItemListModel.fromJson(rawData);
          if (model.success) {
            itemListModel.value = model;
            _applyThemeSetting(model.miniStoreSetting);
            return;
          }
        }
      }

      _themeController.resetThemeColor();
      if (response.error != null) {
        CommonToast.error(message: response.error!.message);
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
}
