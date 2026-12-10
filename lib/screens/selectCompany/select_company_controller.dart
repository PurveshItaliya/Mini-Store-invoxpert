import 'package:get/get.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/routes/app_routes.dart';

import 'model/company_model.dart';

/// Controller for [SelectCompanyScreen].
///
/// Manages the company dropdown list (static for now), computes the current
/// financial year, and routes to [AppRoutes.splash] on company selection.
class SelectCompanyController extends GetxController {
  /// Static company list (to be replaced by API response later).
  final List<CompanyModel> companies = const [
    CompanyModel(
      custId: 'T7U457',
      companyUkeyId: 'Hw2-gkcEZf45-r81-1769671542176',
      companyName: 'PROXLANCER IT SOLUTION',
      companyMobile: '9444444949',
      companyGstno: '27AAACT2727Q1ZW',
      companyAddress:
          '92 SYAMDHAM MANDIR ,SKY VIEW BUILDING ,SHREE SWAMINARAYAN MANDIR ,SURAT ,GUJARAT - 395004',
      pincode: '395004',
      companyStateCode: 24,
      stateName: 'GUJARAT',
      cityName: 'SURAT',
      companyEmailId: 'jay01.monarch@gmail.com',
    ),
  ];

  final Rxn<CompanyModel> selectedCompany = Rxn<CompanyModel>();

  /// Computes the financial year (April–March) based on the current date.
  String get currentFinYear {
    final now = DateTime.now();
    final startYear = now.month >= 4 ? now.year : now.year - 1;
    return '$startYear-${startYear + 1}';
  }

  /// Stores the chosen company and navigates to the company splash loader.
  void onCompanySelected(CompanyModel? company) {
    if (company == null) return;
    selectedCompany.value = company;

    StoreService.to.setCompanySession(
      company: company,
      finYearValue: currentFinYear,
    );

    Get.toNamed(AppRoutes.splash);
  }
}

