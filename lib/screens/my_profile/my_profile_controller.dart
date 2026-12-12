// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/services/auth_service.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/selectCompany/model/company_model.dart';

import 'model/profile_models.dart';

/// Controller for [MyProfileScreen], handling optional customer auth
/// (Sign In / Sign Up / Logout), profile details, order history, and
/// testing company switcher.
class MyProfileController extends GetxController {
  final StoreService _storeService = StoreService.to;
  final AuthService _authService = AuthService.to;
  final ApiService _apiService = Get.find<ApiService>();

  /// Temporary list of companies available for testing.
  static const List<CompanyModel> _testCompanies = [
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

  // ── Company Switcher State ───────────────────────────────────
  final RxBool isRefreshing = false.obs;
  final RxString selectedCompanyUkeyId = ''.obs;
  final RxList<CompanyModel> companies = <CompanyModel>[].obs;

  // ── Profile & Orders State ───────────────────────────────────
  /// `0` = My Profile, `1` = My Orders
  final RxInt activeSection = 0.obs;
  final RxBool isAuthSubmitting = false.obs;
  final RxBool isLoadingStates = false.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxBool isUpdatingProfile = false.obs;
  final RxBool isLoadingOrders = false.obs;

  final RxList<StateItem> states = <StateItem>[].obs;
  final RxList<CityItem> cities = <CityItem>[].obs;
  final Rxn<AccountProfileDetail> profileDetail = Rxn<AccountProfileDetail>();
  final RxList<OrderHistoryItem> orders = <OrderHistoryItem>[].obs;

  // ── Editable Profile Form Controllers ────────────────────────
  final TextEditingController accountNameCtrl = TextEditingController();
  final TextEditingController mobileCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController address1Ctrl = TextEditingController();
  final TextEditingController address2Ctrl = TextEditingController();
  final TextEditingController address3Ctrl = TextEditingController();
  final TextEditingController pincodeCtrl = TextEditingController();
  final RxnInt profileStateId = RxnInt();
  final RxnInt profileCityId = RxnInt();

  UserSession? get currentUser => _authService.currentUser.value;
  bool get isLoggedIn => _authService.isLoggedIn;
  CompanyModel? get activeCompany => _storeService.selectedCompany.value;

  String get effectiveCustId {
    final fromItem =
        _storeService.itemListModel.value?.custId.trim() ?? '';
    if (fromItem.isNotEmpty) return fromItem;
    final fromCompany = activeCompany?.custId.trim() ?? '';
    if (fromCompany.isNotEmpty) return fromCompany;
    return currentUser?.custId.trim().isNotEmpty == true
        ? currentUser!.custId.trim()
        : 'T7U457';
  }

  String get effectiveCompanyUkeyId {
    final fromItem =
        _storeService.itemListModel.value?.companyDetails.companyUkeyId
            .trim() ??
        '';
    if (fromItem.isNotEmpty) return fromItem;
    final fromCompany = activeCompany?.companyUkeyId.trim() ?? '';
    if (fromCompany.isNotEmpty) return fromCompany;
    return currentUser?.companyUkeyId.trim().isNotEmpty == true
        ? currentUser!.companyUkeyId.trim()
        : 'Hw2-gkcEZf45-r81-1769671542176';
  }

  String get effectiveBranchUkeyId {
    final fromUser = currentUser?.branchUkeyId.trim() ?? '';
    return fromUser.isNotEmpty ? fromUser : '';
  }

  String get activeFinYear => _storeService.finYear.value.trim().isNotEmpty
      ? _storeService.finYear.value.trim()
      : StoreService.computeCurrentFinYear();

  @override
  void onInit() {
    super.onInit();
    _syncCompanies();
    if (isLoggedIn) {
      _populateProfileFromSession(currentUser!);
      loadAuthenticatedData();
    }
  }

  @override
  void onClose() {
    accountNameCtrl.dispose();
    mobileCtrl.dispose();
    emailCtrl.dispose();
    address1Ctrl.dispose();
    address2Ctrl.dispose();
    address3Ctrl.dispose();
    pincodeCtrl.dispose();
    super.onClose();
  }

  /// Loads profile details, states/cities, and order history for the signed-in user.
  Future<void> loadAuthenticatedData() async {
    if (!isLoggedIn) return;
    await Future.wait([
      fetchStatesAndCities(),
      fetchAccountProfile(),
      fetchOrderHistory(),
    ]);
  }

  /// Fetches public State and City lists for Sign Up and Profile dropdowns.
  Future<void> fetchStatesAndCities({bool force = false}) async {
    if (!force && states.isNotEmpty && cities.isNotEmpty) return;
    isLoadingStates.value = true;
    try {
      final results = await Future.wait([
        _apiService.get<dynamic>(
          ApiEndpoints.getStateListPublic,
          enableLogging: kDebugMode,
        ),
        _apiService.get<dynamic>(
          ApiEndpoints.getCityListPublic,
          enableLogging: kDebugMode,
        ),
      ]);

      final stateRes = results[0];
      if (stateRes.isSuccess && stateRes.data != null) {
        final raw = stateRes.data is String
            ? jsonDecode(stateRes.data as String)
            : stateRes.data;
        if (raw is List) {
          states.assignAll(
            raw
                .whereType<Map<String, dynamic>>()
                .map(StateItem.fromJson)
                .toList(),
          );
        }
      }

      final cityRes = results[1];
      if (cityRes.isSuccess && cityRes.data != null) {
        final raw = cityRes.data is String
            ? jsonDecode(cityRes.data as String)
            : cityRes.data;
        if (raw is List) {
          cities.assignAll(
            raw
                .whereType<Map<String, dynamic>>()
                .map(CityItem.fromJson)
                .toList(),
          );
        }
      }
    } catch (_) {
      // Handled gracefully with empty lists.
    } finally {
      isLoadingStates.value = false;
    }
  }

  List<CityItem> citiesForState(int? stateId) {
    if (stateId == null || stateId == 0) return const [];
    return cities.where((c) => c.stateId == stateId).toList();
  }

  /// Signs in an existing customer account using `api/auth/loginByAccount`.
  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    if (isAuthSubmitting.value) return false;
    isAuthSubmitting.value = true;
    try {
      final response = await _apiService.post<dynamic>(
        ApiEndpoints.loginByAccount,
        data: {
          'CustId': effectiveCustId,
          'Username': username.trim(),
          'Password': password,
          'DeviceType': AuthService.deviceType,
        },
        enableLogging: kDebugMode,
      );

      if (response.isSuccess && response.data != null) {
        final raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map<String, dynamic> && raw['success'] == true) {
          final session = UserSession.fromJson(raw);
          await _authService.saveSession(session);
          _populateProfileFromSession(session);
          CommonToast.success(
            message: (raw['message'] ?? 'Signed in successfully').toString(),
          );
          await loadAuthenticatedData();
          return true;
        }
        final msg = (raw is Map ? raw['message'] : null) ?? 'Sign in failed';
        CommonToast.error(message: msg.toString());
        return false;
      }

      CommonToast.error(
        message: response.error?.message ?? 'Invalid username or password',
      );
      return false;
    } catch (_) {
      CommonToast.error(message: 'Unable to sign in. Please try again.');
      return false;
    } finally {
      isAuthSubmitting.value = false;
    }
  }

  /// Registers a new customer account using `api/ledger/registerAccount`.
  Future<bool> registerAccount({
    required String name,
    required String username,
    required String password,
    required String mobile,
    required String email,
    required String address1,
    required String address2,
    required StateItem state,
    required CityItem city,
    required String pincode,
  }) async {
    if (isAuthSubmitting.value) return false;
    isAuthSubmitting.value = true;
    try {
      final addressUkeyId = _generateAddressUkeyId();
      final payload = {
        'Master': {
          'CompanyUkeyID': effectiveCompanyUkeyId,
          'AccountName': name.trim(),
          'AccUserName': username.trim(),
          'AccPassword': password,
          'Email': email.trim(),
          'Mobile1': mobile.trim(),
        },
        'Addresses': [
          {
            'addressUkeyId': addressUkeyId,
            'address': address1.trim(),
            'Add2': address2.trim(),
            'Add3': '',
            'Email': email.trim(),
            'MobileNumber': mobile.trim(),
            'Mobile2': '',
            'Mobile3': '',
            'stateId': state.stateId,
            'StateName': state.stateName,
            'StateCode': state.stateCode,
            'cityId': city.cityId,
            'CityName': city.cityName,
            'ContectPerson': '',
            'pincode': pincode.trim(),
            'IsPrimaryAddress': true,
            'Mode': 'Account',
            'TypeOfAddress': 'Default',
            'AddGSTno': '',
            'GoogleLocation': '',
          },
        ],
        'DeviceType': AuthService.deviceType,
      };

      final response = await _apiService.post<dynamic>(
        ApiEndpoints.registerAccount,
        queryParameters: {'CustId': effectiveCustId},
        data: payload,
        enableLogging: kDebugMode,
      );

      if (response.isSuccess && response.data != null) {
        final raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map<String, dynamic> && raw['success'] == true) {
          final session = UserSession.fromJson(raw);
          await _authService.saveSession(session);
          _populateProfileFromSession(session);
          CommonToast.success(
            message: (raw['message'] ?? 'Account created successfully')
                .toString(),
          );
          await loadAuthenticatedData();
          return true;
        }
        final msg =
            (raw is Map ? raw['message'] : null) ?? 'Registration failed';
        CommonToast.error(message: msg.toString());
        return false;
      }

      CommonToast.error(
        message: response.error?.message ?? 'Unable to register account',
      );
      return false;
    } catch (_) {
      CommonToast.error(
        message: 'Unable to create account. Please try again.',
      );
      return false;
    } finally {
      isAuthSubmitting.value = false;
    }
  }

  /// Fetches full account profile and address from `api/ledger/accountListById`.
  Future<void> fetchAccountProfile() async {
    final user = currentUser;
    if (user == null || user.accountUkeyId.isEmpty) return;

    isLoadingProfile.value = true;
    try {
      final response = await _apiService.get<dynamic>(
        ApiEndpoints.accountListById,
        queryParameters: {
          'CompanyUkeyID': user.companyUkeyId.isNotEmpty
              ? user.companyUkeyId
              : effectiveCompanyUkeyId,
          'Finyear': '',
          'BranchUkeyID': effectiveBranchUkeyId,
          'AccountUkeyID': user.accountUkeyId,
        },
        enableLogging: kDebugMode,
      );

      if (response.isSuccess && response.data != null) {
        final raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map<String, dynamic> && raw['success'] == true) {
          final detail = AccountProfileDetail.fromJson(raw);
          profileDetail.value = detail;
          _populateProfileFromDetail(detail);
        }
      }
    } catch (_) {
      // Keep session values if profile fetch fails.
    } finally {
      isLoadingProfile.value = false;
    }
  }

  /// Fetches customer order history from `api/transaction/TransactionRegisterList`.
  Future<void> fetchOrderHistory() async {
    final user = currentUser;
    if (user == null || user.accountUkeyId.isEmpty) return;

    isLoadingOrders.value = true;
    try {
      final finYear = activeFinYear;
      final parts = finYear.split('-');
      final startYear = parts.isNotEmpty ? parts[0] : '${DateTime.now().year}';
      final endYear = parts.length > 1
          ? parts[1]
          : '${(int.tryParse(startYear) ?? DateTime.now().year) + 1}';

      final response = await _apiService.get<dynamic>(
        ApiEndpoints.transactionRegisterList,
        queryParameters: {
          'CompanyUKeyID': user.companyUkeyId.isNotEmpty
              ? user.companyUkeyId
              : effectiveCompanyUkeyId,
          'BranchUkeyID': effectiveBranchUkeyId,
          'Finyear': finYear,
          'StartDate': '$startYear-04-01',
          'EndDate': '$endYear-03-31',
          'TransMode': 'SalesOrder',
          'AccountUkeyId': user.accountUkeyId,
          'BookUkeyID': '',
          'LedgerEffect': 'both',
        },
        enableLogging: kDebugMode,
      );

      if (response.isSuccess && response.data != null) {
        final raw = response.data is String
            ? jsonDecode(response.data as String)
            : response.data;
        if (raw is Map<String, dynamic> && raw['success'] == true) {
          final rawList = raw['data'] is List ? raw['data'] as List : const [];
          orders.assignAll(
            rawList
                .whereType<Map<String, dynamic>>()
                .map(OrderHistoryItem.fromJson)
                .toList(),
          );
        }
      }
    } catch (_) {
      // Keep existing list on error.
    } finally {
      isLoadingOrders.value = false;
    }
  }

  void resetProfileForm() {
    final detail = profileDetail.value;
    if (detail != null) {
      _populateProfileFromDetail(detail);
    } else if (currentUser != null) {
      _populateProfileFromSession(currentUser!);
    }
  }

  /// Validates and saves updated profile & address details locally to the session.
  Future<void> updateProfileDetails() async {
    final user = currentUser;
    if (user == null || isUpdatingProfile.value) return;

    final name = accountNameCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final addr1 = address1Ctrl.text.trim();
    final addr2 = address2Ctrl.text.trim();
    final addr3 = address3Ctrl.text.trim();
    final pincode = pincodeCtrl.text.trim();

    if (name.isEmpty || addr1.isEmpty || pincode.isEmpty) {
      CommonToast.error(message: 'Please fill all required fields');
      return;
    }

    final selectedState = states.firstWhereOrNull(
      (s) => s.stateId == profileStateId.value,
    );
    final selectedCity = cities.firstWhereOrNull(
      (c) => c.cityId == profileCityId.value,
    );

    if (selectedState == null || selectedCity == null) {
      CommonToast.error(message: 'Please select State and City');
      return;
    }

    isUpdatingProfile.value = true;
    try {
      final updatedSession = UserSession(
        token: user.token,
        accountUkeyId: user.accountUkeyId,
        accountName: name,
        mobile1: user.mobile1,
        email: email,
        custId: user.custId,
        companyUkeyId: user.companyUkeyId,
        branchUkeyId: user.branchUkeyId,
        firmUkeyId: user.firmUkeyId,
        stateName: selectedState.stateName,
        stateId: selectedState.stateId,
        cityName: selectedCity.cityName,
        cityId: selectedCity.cityId,
        pincode: pincode,
        address: addr1,
      );
      await _authService.saveSession(updatedSession);

      final existingDetail = profileDetail.value;
      final existingAddr = existingDetail?.primaryAddress;
      profileDetail.value = AccountProfileDetail(
        accountUkeyId: user.accountUkeyId,
        accountName: name,
        mobile1: user.mobile1,
        email: email,
        userName: existingDetail?.userName ?? '',
        addresses: [
          AccountAddress(
            addressUkeyId: existingAddr?.addressUkeyId ?? '',
            address: addr1,
            add2: addr2,
            add3: addr3,
            stateId: selectedState.stateId,
            stateName: selectedState.stateName,
            stateCode: selectedState.stateCode,
            cityId: selectedCity.cityId,
            cityName: selectedCity.cityName,
            pincode: pincode,
            mobileNumber: user.mobile1,
            email: email,
            isPrimaryAddress: true,
          ),
        ],
      );

      CommonToast.success(message: 'Profile details updated');
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    profileDetail.value = null;
    orders.clear();
    activeSection.value = 0;
    accountNameCtrl.clear();
    mobileCtrl.clear();
    emailCtrl.clear();
    address1Ctrl.clear();
    address2Ctrl.clear();
    address3Ctrl.clear();
    pincodeCtrl.clear();
    profileStateId.value = null;
    profileCityId.value = null;
    CommonToast.info(message: 'Signed out');
  }

  void _populateProfileFromSession(UserSession session) {
    accountNameCtrl.text = session.accountName;
    mobileCtrl.text = session.mobile1;
    emailCtrl.text = session.email;
    address1Ctrl.text = session.address;
    pincodeCtrl.text = session.pincode;
    profileStateId.value = session.stateId > 0 ? session.stateId : null;
    profileCityId.value = session.cityId > 0 ? session.cityId : null;
  }

  void _populateProfileFromDetail(AccountProfileDetail detail) {
    accountNameCtrl.text = detail.accountName;
    mobileCtrl.text = detail.mobile1;
    emailCtrl.text = detail.email;
    final addr = detail.primaryAddress;
    if (addr != null) {
      address1Ctrl.text = addr.address;
      address2Ctrl.text = addr.add2;
      address3Ctrl.text = addr.add3;
      pincodeCtrl.text = addr.pincode;
      profileStateId.value = addr.stateId > 0 ? addr.stateId : null;
      profileCityId.value = addr.cityId > 0 ? addr.cityId : null;
    }
  }

  String _generateAddressUkeyId() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random();
    final part1 = List.generate(3, (_) => chars[rand.nextInt(chars.length)])
        .join();
    final part2 = List.generate(8, (_) => chars[rand.nextInt(chars.length)])
        .join();
    final ts = DateTime.now().millisecondsSinceEpoch;
    return '$part1-$part2-AcMst-$ts';
  }

  // ── Company Switcher Methods ─────────────────────────────────

  void _syncCompanies() {
    final map = <String, CompanyModel>{};
    final current = _storeService.selectedCompany.value;
    if (current != null && current.companyUkeyId.trim().isNotEmpty) {
      map[current.companyUkeyId.trim()] = current;
    }
    for (final company in _testCompanies) {
      map.putIfAbsent(company.companyUkeyId.trim(), () => company);
    }

    companies.assignAll(map.values.toList());
    selectedCompanyUkeyId.value = current?.companyUkeyId.trim().isNotEmpty == true
        ? current!.companyUkeyId.trim()
        : (companies.isNotEmpty ? companies.first.companyUkeyId.trim() : '');
  }

  /// Switches the active company for testing and reloads store data.
  Future<void> onCompanyChanged(String? companyUkeyId) async {
    if (companyUkeyId == null || companyUkeyId.trim().isEmpty) return;
    final matched = companies.firstWhereOrNull(
      (c) => c.companyUkeyId.trim() == companyUkeyId.trim(),
    );
    if (matched == null) return;

    selectedCompanyUkeyId.value = matched.companyUkeyId.trim();
    _storeService.setCompanySession(
      company: matched,
      finYearValue: activeFinYear,
    );

    await refreshCompanyData();
  }

  /// Refreshes storefront items and theme settings for the active company.
  Future<void> refreshCompanyData() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      // Clear cached item list so HomeController uses the active company context.
      _storeService.itemListModel.value = null;

      if (Get.isRegistered<HomeController>()) {
        await Get.find<HomeController>().fetchStoreItems();
      }
      _syncCompanies();
      CommonToast.success(message: 'Company data refreshed');
    } finally {
      isRefreshing.value = false;
    }
  }
}
