import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/screens/selectCompany/model/company_model.dart';

import 'model/item_model.dart';

/// Controller for [HomeScreen].
///
/// Reads storefront items and company context preloaded during [SplashScreen].
class HomeController extends GetxController {
  final StoreService _storeService = StoreService.to;

  ItemListModel? get itemListModel => _storeService.itemListModel.value;
  CompanyModel? get selectedCompany => _storeService.selectedCompany.value;
  String get finYear => _storeService.finYear.value;

  /// Uppercase company name from the `CustidWiseItemList` API response,
  /// falling back to the selected company or [AppStrings.appName].
  String get companyName {
    final apiName = itemListModel?.companyDetails.companyName.trim() ?? '';
    if (apiName.isNotEmpty) return apiName.toUpperCase();

    final selectedName = selectedCompany?.companyName.trim() ?? '';
    if (selectedName.isNotEmpty) return selectedName.toUpperCase();

    return AppStrings.appName.toUpperCase();
  }
}
