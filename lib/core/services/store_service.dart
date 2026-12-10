import 'package:get/get.dart';
import 'package:mini_store_application/screens/home/model/item_model.dart';
import 'package:mini_store_application/screens/selectCompany/model/company_model.dart';

/// Shared session state holding the selected company, computed financial year,
/// and preloaded storefront items across screens.
class StoreService extends GetxService {
  static StoreService get to => Get.isRegistered<StoreService>()
      ? Get.find<StoreService>()
      : Get.put<StoreService>(StoreService(), permanent: true);

  final Rxn<CompanyModel> selectedCompany = Rxn<CompanyModel>();
  final RxString finYear = ''.obs;
  final Rxn<ItemListModel> itemListModel = Rxn<ItemListModel>();

  /// Saves the selected company and computed financial year before loading splash data.
  void setCompanySession({
    required CompanyModel company,
    required String finYearValue,
  }) {
    selectedCompany.value = company;
    finYear.value = finYearValue;
    itemListModel.value = null;
  }
}

