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
  final RxnString deepLinkedProductId = RxnString();

  /// Computes the April–March financial year string (e.g. `2026-2027`).
  static String computeCurrentFinYear([DateTime? date]) {
    final now = date ?? DateTime.now();
    final startYear = now.month >= 4 ? now.year : now.year - 1;
    return '$startYear-${startYear + 1}';
  }

  /// Saves the selected company and computed financial year before loading splash data.
  void setCompanySession({
    required CompanyModel company,
    required String finYearValue,
    String? productId,
  }) {
    selectedCompany.value = company;
    finYear.value = finYearValue;
    itemListModel.value = null;
    deepLinkedProductId.value =
        (productId != null && productId.trim().isNotEmpty)
            ? productId.trim()
            : null;
  }

  /// Configures session context from an incoming deep link before routing to [SplashScreen].
  void setDeepLinkSession({
    required String custId,
    required String companyUkeyId,
    String? finYearValue,
    String? productId,
    CompanyModel? matchedCompany,
  }) {
    final resolvedFinYear =
        (finYearValue != null && finYearValue.trim().isNotEmpty)
            ? finYearValue.trim()
            : computeCurrentFinYear();

    final company =
        matchedCompany ??
        CompanyModel(
          custId: custId.trim(),
          companyUkeyId: companyUkeyId.trim(),
          companyName: '',
          companyMobile: '',
          companyGstno: '',
          companyAddress: '',
          pincode: '',
          companyStateCode: 0,
          stateName: '',
          cityName: '',
          companyEmailId: '',
        );

    setCompanySession(
      company: company,
      finYearValue: resolvedFinYear,
      productId: productId,
    );
  }

  /// Updates [selectedCompany] with full metadata returned by `CustidWiseItemList`.
  void updateCompanyFromDetails(
    CompanyDetails details, {
    String? custIdOverride,
  }) {
    final currentCustId =
        custIdOverride?.trim().isNotEmpty == true
            ? custIdOverride!.trim()
            : (selectedCompany.value?.custId ?? '');

    if (details.companyUkeyId.isEmpty && currentCustId.isEmpty) return;

    selectedCompany.value = CompanyModel(
      custId: currentCustId,
      companyUkeyId:
          details.companyUkeyId.isNotEmpty
              ? details.companyUkeyId
              : (selectedCompany.value?.companyUkeyId ?? ''),
      companyName: details.companyName,
      companyMobile: details.companyMobile,
      companyGstno: details.companyGstno,
      companyAddress: details.companyAddress,
      pincode: details.pincode,
      companyStateCode: details.companyStateCode,
      stateName: details.stateName,
      cityName: details.cityName,
      companyEmailId: details.companyEmailId,
    );
  }
}
