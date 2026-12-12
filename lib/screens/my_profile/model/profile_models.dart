/// State item returned by `api/other/getStateListPublic`.
class StateItem {
  final int stateId;
  final String stateName;
  final String shortCode;
  final int stateCode;

  const StateItem({
    required this.stateId,
    required this.stateName,
    required this.shortCode,
    required this.stateCode,
  });

  factory StateItem.fromJson(Map<String, dynamic> json) {
    return StateItem(
      stateId: _toInt(json['StateID']),
      stateName: (json['StateName'] ?? '').toString().trim(),
      shortCode: (json['ShortCode'] ?? '').toString().trim(),
      stateCode: _toInt(json['StateCode']),
    );
  }
}

/// City item returned by `api/other/getCityListPublic`.
class CityItem {
  final int cityId;
  final String cityIdNew;
  final String cityName;
  final int stateId;
  final String stdCode;

  const CityItem({
    required this.cityId,
    required this.cityIdNew,
    required this.cityName,
    required this.stateId,
    required this.stdCode,
  });

  factory CityItem.fromJson(Map<String, dynamic> json) {
    return CityItem(
      cityId: _toInt(json['CityID']),
      cityIdNew: (json['CityID_New'] ?? '').toString().trim(),
      cityName: (json['CityName'] ?? '').toString().trim(),
      stateId: _toInt(json['StateID']),
      stdCode: (json['STDCode'] ?? '').toString().trim(),
    );
  }
}

/// Customer address returned in `api/ledger/accountListById`.
class AccountAddress {
  final String addressUkeyId;
  final String address;
  final String add2;
  final String add3;
  final int stateId;
  final String stateName;
  final int stateCode;
  final int cityId;
  final String cityName;
  final String pincode;
  final String mobileNumber;
  final String email;
  final bool isPrimaryAddress;

  const AccountAddress({
    required this.addressUkeyId,
    required this.address,
    required this.add2,
    required this.add3,
    required this.stateId,
    required this.stateName,
    required this.stateCode,
    required this.cityId,
    required this.cityName,
    required this.pincode,
    required this.mobileNumber,
    required this.email,
    required this.isPrimaryAddress,
  });

  factory AccountAddress.fromJson(Map<String, dynamic> json) {
    return AccountAddress(
      addressUkeyId: (json['addressUkeyId'] ?? '').toString(),
      address: (json['address'] ?? '').toString().trim(),
      add2: (json['Add2'] ?? '').toString().trim(),
      add3: (json['Add3'] ?? '').toString().trim(),
      stateId: _toInt(json['stateId']),
      stateName: (json['StateName'] ?? '').toString().trim(),
      stateCode: _toInt(json['StateCode']),
      cityId: _toInt(json['cityId']),
      cityName: (json['CityName'] ?? '').toString().trim(),
      pincode: (json['pincode'] ?? '').toString().trim(),
      mobileNumber: (json['MobileNumber'] ?? '').toString().trim(),
      email: (json['Email'] ?? '').toString().trim(),
      isPrimaryAddress: json['IsPrimaryAddress'] == true,
    );
  }
}

/// Customer account profile returned by `api/ledger/accountListById`.
class AccountProfileDetail {
  final String accountUkeyId;
  final String accountName;
  final String mobile1;
  final String email;
  final String userName;
  final List<AccountAddress> addresses;

  const AccountProfileDetail({
    required this.accountUkeyId,
    required this.accountName,
    required this.mobile1,
    required this.email,
    required this.userName,
    required this.addresses,
  });

  AccountAddress? get primaryAddress {
    if (addresses.isEmpty) return null;
    for (final addr in addresses) {
      if (addr.isPrimaryAddress) return addr;
    }
    return addresses.first;
  }

  factory AccountProfileDetail.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawAddresses = json['address'] is List
        ? json['address'] as List
        : const [];

    return AccountProfileDetail(
      accountUkeyId: (data['AccountUkeyID'] ?? '').toString(),
      accountName: (data['AccountName'] ?? '').toString().trim(),
      mobile1: (data['Mobile1'] ?? '').toString().trim(),
      email: (data['Email'] ?? '').toString().trim(),
      userName: (data['AccUserName'] ?? data['UserName'] ?? '').toString(),
      addresses: rawAddresses
          .whereType<Map<String, dynamic>>()
          .map(AccountAddress.fromJson)
          .toList(),
    );
  }
}

/// Order history entry returned by `api/transaction/TransactionRegisterList`.
class OrderHistoryItem {
  final String transactionUkeyId;
  final String voucherNo;
  final String voucherDate;
  final String trnStatus;
  final String totTaxableAmt;
  final String totGstAmt;
  final String totNetAmt;
  final String totalQty;
  final String invoiceType;
  final String remarks;

  const OrderHistoryItem({
    required this.transactionUkeyId,
    required this.voucherNo,
    required this.voucherDate,
    required this.trnStatus,
    required this.totTaxableAmt,
    required this.totGstAmt,
    required this.totNetAmt,
    required this.totalQty,
    required this.invoiceType,
    required this.remarks,
  });

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    return OrderHistoryItem(
      transactionUkeyId: (json['TransactionUkeyId'] ?? '').toString(),
      voucherNo: (json['VoucherNo'] ?? '').toString().trim(),
      voucherDate: (json['VoucherDate'] ?? '').toString().trim(),
      trnStatus: (json['TrnStatus'] ?? 'Pending').toString().trim(),
      totTaxableAmt: (json['TotTaxableAmt'] ?? '0.00').toString(),
      totGstAmt: (json['TotGSTAmt'] ?? '0.00').toString(),
      totNetAmt: (json['TotNetAmt'] ?? '0.00').toString(),
      totalQty: (json['TotalQty'] ?? '0').toString(),
      invoiceType: (json['InvoiceType'] ?? '').toString().trim(),
      remarks: (json['Remarks'] ?? '').toString().trim(),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse((value ?? '').toString()) ?? 0;
}

