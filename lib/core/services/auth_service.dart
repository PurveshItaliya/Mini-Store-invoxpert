import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted customer account session returned by `loginByAccount` or `registerAccount`.
class UserSession {
  final String token;
  final String accountUkeyId;
  final String accountName;
  final String mobile1;
  final String email;
  final String custId;
  final String companyUkeyId;
  final String branchUkeyId;
  final String firmUkeyId;
  final String stateName;
  final int stateId;
  final String cityName;
  final int cityId;
  final String pincode;
  final String address;

  const UserSession({
    required this.token,
    required this.accountUkeyId,
    required this.accountName,
    required this.mobile1,
    required this.email,
    required this.custId,
    required this.companyUkeyId,
    required this.branchUkeyId,
    required this.firmUkeyId,
    required this.stateName,
    required this.stateId,
    required this.cityName,
    required this.cityId,
    required this.pincode,
    required this.address,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      token: (json['token'] ?? '').toString(),
      accountUkeyId: (json['AccountUkeyID'] ?? '').toString(),
      accountName: (json['AccountName'] ?? '').toString(),
      mobile1: (json['Mobile1'] ?? '').toString(),
      email: (json['Email'] ?? '').toString(),
      custId: (json['CustId'] ?? '').toString(),
      companyUkeyId: (json['CompanyUkeyID'] ?? '').toString(),
      branchUkeyId: (json['BranchUkeyId'] ?? '').toString(),
      firmUkeyId: (json['FirmUkeyId'] ?? '').toString(),
      stateName: (json['StateName'] ?? '').toString(),
      stateId: _toInt(json['stateId']),
      cityName: (json['CityName'] ?? '').toString(),
      cityId: _toInt(json['cityId']),
      pincode: (json['pincode'] ?? '').toString(),
      address: (json['Address'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'AccountUkeyID': accountUkeyId,
        'AccountName': accountName,
        'Mobile1': mobile1,
        'Email': email,
        'CustId': custId,
        'CompanyUkeyID': companyUkeyId,
        'BranchUkeyId': branchUkeyId,
        'FirmUkeyId': firmUkeyId,
        'StateName': stateName,
        'stateId': stateId,
        'CityName': cityName,
        'cityId': cityId,
        'pincode': pincode,
        'Address': address,
      };

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse((value ?? '').toString()) ?? 0;
  }
}

/// Global optional authentication & session service.
///
/// Users can browse and build a cart without logging in; signing in/up is
/// available from Profile (and at order placement time).
class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  static const String _storageKey = 'mini_store_user_session';

  final Rxn<UserSession> currentUser = Rxn<UserSession>();

  bool get isLoggedIn =>
      currentUser.value != null && currentUser.value!.token.isNotEmpty;

  /// Platform-specific DeviceType value (`ANDROID` or `IOS`).
  static String get deviceType {
    if (kIsWeb) return 'Web';
    if (Platform.isIOS) return 'IOS';
    return 'ANDROID';
  }

  Future<AuthService> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final session = UserSession.fromJson(decoded);
          if (session.token.isNotEmpty) {
            currentUser.value = session;
            if (Get.isRegistered<ApiService>()) {
              Get.find<ApiService>().setAuthToken(session.token);
            }
          }
        }
      }
    } catch (_) {
      // Ignore corrupt local session data.
    }
    return this;
  }

  Future<void> saveSession(UserSession session) async {
    currentUser.value = session;
    if (Get.isRegistered<ApiService>() && session.token.isNotEmpty) {
      Get.find<ApiService>().setAuthToken(session.token);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(session.toJson()));
  }

  Future<void> logout() async {
    currentUser.value = null;
    if (Get.isRegistered<ApiService>()) {
      Get.find<ApiService>().clearAuthToken();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

