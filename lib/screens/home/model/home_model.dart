import 'dart:convert';

/// Parses a JSON string into a [HomeModel].
HomeModel homeModelFromJson(String str) =>
    HomeModel.fromJson(json.decode(str) as Map<String, dynamic>);

/// Serializes a [HomeModel] into a JSON string.
String homeModelToJson(HomeModel data) => json.encode(data.toJson());

List<T> _parseList<T>(
  dynamic raw,
  T Function(Map<String, dynamic> json) fromJson,
) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map<String, dynamic>>()
      .map(fromJson)
      .toList();
}

String? _asString(dynamic value) => value?.toString();

bool? _toBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return null;
}

double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

/// Root response model for the Home / Mini-Store storefront payload.
class HomeModel {
  final bool? success;
  final String? custId;
  final CompanyDetails? companyDetails;
  final List<ItemDetail> itemDetails;
  final List<MiniStoreSetting> miniStoreSetting;
  final List<DocumentModel> carousel;

  const HomeModel({
    this.success,
    this.custId,
    this.companyDetails,
    this.itemDetails = const [],
    this.miniStoreSetting = const [],
    this.carousel = const [],
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      success: _toBool(json['success']),
      custId: _asString(json['CustId']),
      companyDetails: json['CompanyDetails'] is Map<String, dynamic>
          ? CompanyDetails.fromJson(
              json['CompanyDetails'] as Map<String, dynamic>,
            )
          : null,
      itemDetails: _parseList(json['ItemDetails'], ItemDetail.fromJson),
      miniStoreSetting: _parseList(
        json['MiniStoreSetting'],
        MiniStoreSetting.fromJson,
      ),
      carousel: _parseList(json['Carousel'], DocumentModel.fromJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'CustId': custId,
      'CompanyDetails': companyDetails?.toJson(),
      'ItemDetails': itemDetails.map((e) => e.toJson()).toList(),
      'MiniStoreSetting': miniStoreSetting.map((e) => e.toJson()).toList(),
      'Carousel': carousel.map((e) => e.toJson()).toList(),
    };
  }

  HomeModel copyWith({
    bool? success,
    String? custId,
    CompanyDetails? companyDetails,
    List<ItemDetail>? itemDetails,
    List<MiniStoreSetting>? miniStoreSetting,
    List<DocumentModel>? carousel,
  }) {
    return HomeModel(
      success: success ?? this.success,
      custId: custId ?? this.custId,
      companyDetails: companyDetails ?? this.companyDetails,
      itemDetails: itemDetails ?? this.itemDetails,
      miniStoreSetting: miniStoreSetting ?? this.miniStoreSetting,
      carousel: carousel ?? this.carousel,
    );
  }

  /// Returns the raw `SettingValue` for a given [settingKey], if present.
  String? settingValue(String settingKey) {
    for (final setting in miniStoreSetting) {
      if (setting.settingKey == settingKey) return setting.settingValue;
    }
    return null;
  }

  /// Evaluates a boolean mini-store setting by [settingKey].
  bool isSettingEnabled(String settingKey, {bool fallback = false}) {
    final value = settingValue(settingKey)?.toLowerCase();
    if (value == 'true') return true;
    if (value == 'false') return false;
    return fallback;
  }

  bool get showLogo => isSettingEnabled('LogoSetting');
  bool get showCompanyName => isSettingEnabled('CompanyNameSetting');
  bool get showPrice => isSettingEnabled('PriceSetting');
  bool get showCategory => isSettingEnabled('CategorySetting');
  bool get allowImageUpload => isSettingEnabled('ImageUpload');
  String? get themeColorHex => settingValue('ThemeSetting');
}

/// Store / company metadata returned in `CompanyDetails`.
class CompanyDetails {
  final String? companyUkeyId;
  final String? companyName;
  final String? companyMobile;
  final String? companyGstno;
  final String? companyAddress;
  final String? pincode;
  final int? companyStateCode;
  final String? stateName;
  final String? cityName;
  final String? companyEmailId;
  final List<DocumentModel> document;

  const CompanyDetails({
    this.companyUkeyId,
    this.companyName,
    this.companyMobile,
    this.companyGstno,
    this.companyAddress,
    this.pincode,
    this.companyStateCode,
    this.stateName,
    this.cityName,
    this.companyEmailId,
    this.document = const [],
  });

  factory CompanyDetails.fromJson(Map<String, dynamic> json) {
    return CompanyDetails(
      companyUkeyId: _asString(json['CompanyUkeyId']),
      companyName: _asString(json['CompanyName']),
      companyMobile: _asString(json['CompanyMobile']),
      companyGstno: _asString(json['CompanyGstno']),
      companyAddress: _asString(json['CompanyAddress']),
      pincode: _asString(json['pincode']),
      companyStateCode: _toInt(json['CompanyStateCode']),
      stateName: _asString(json['StateName']),
      cityName: _asString(json['CityName']),
      companyEmailId: _asString(json['CompanyEmailId']),
      document: _parseList(json['Document'], DocumentModel.fromJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'CompanyUkeyId': companyUkeyId,
      'CompanyName': companyName,
      'CompanyMobile': companyMobile,
      'CompanyGstno': companyGstno,
      'CompanyAddress': companyAddress,
      'pincode': pincode,
      'CompanyStateCode': companyStateCode,
      'StateName': stateName,
      'CityName': cityName,
      'CompanyEmailId': companyEmailId,
      'Document': document.map((e) => e.toJson()).toList(),
    };
  }

  CompanyDetails copyWith({
    String? companyUkeyId,
    String? companyName,
    String? companyMobile,
    String? companyGstno,
    String? companyAddress,
    String? pincode,
    int? companyStateCode,
    String? stateName,
    String? cityName,
    String? companyEmailId,
    List<DocumentModel>? document,
  }) {
    return CompanyDetails(
      companyUkeyId: companyUkeyId ?? this.companyUkeyId,
      companyName: companyName ?? this.companyName,
      companyMobile: companyMobile ?? this.companyMobile,
      companyGstno: companyGstno ?? this.companyGstno,
      companyAddress: companyAddress ?? this.companyAddress,
      pincode: pincode ?? this.pincode,
      companyStateCode: companyStateCode ?? this.companyStateCode,
      stateName: stateName ?? this.stateName,
      cityName: cityName ?? this.cityName,
      companyEmailId: companyEmailId ?? this.companyEmailId,
      document: document ?? this.document,
    );
  }

  /// Finds the first attached document matching [type] (e.g., `Logo`, `Signature`, `Watermark`).
  DocumentModel? documentByType(String type) {
    for (final doc in document) {
      if (doc.type?.toLowerCase() == type.toLowerCase()) return doc;
    }
    return null;
  }
}

/// Product/item entry returned in `ItemDetails`.
class ItemDetail {
  final String? itemUkeyID;
  final String? itemGroupName;
  final String? itemName;
  final String? alias;
  final String? sku;
  final double? mrp;
  final double? saleRateExcl;
  final String? barcodeNo;
  final String? decription;
  final bool? isActive;
  final bool? isReturnable;
  final double? discount;
  final double? balQty;
  final double? balQCount;
  final double? balWeight;
  final double? gstPer;
  final List<DocumentModel> document;

  const ItemDetail({
    this.itemUkeyID,
    this.itemGroupName,
    this.itemName,
    this.alias,
    this.sku,
    this.mrp,
    this.saleRateExcl,
    this.barcodeNo,
    this.decription,
    this.isActive,
    this.isReturnable,
    this.discount,
    this.balQty,
    this.balQCount,
    this.balWeight,
    this.gstPer,
    this.document = const [],
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) {
    return ItemDetail(
      itemUkeyID: _asString(json['ItemUkeyID']),
      itemGroupName: _asString(json['ItemGroupName']),
      itemName: _asString(json['ItemName']),
      alias: _asString(json['Alias']),
      sku: _asString(json['SKU']),
      mrp: _toDouble(json['MRP']),
      saleRateExcl: _toDouble(json['SaleRateExcl']),
      barcodeNo: _asString(json['BarcodeNo']),
      decription: _asString(json['Decription']),
      isActive: _toBool(json['IsActive']),
      isReturnable: _toBool(json['IsReturnable']),
      discount: _toDouble(json['Discount']),
      balQty: _toDouble(json['BalQty']),
      balQCount: _toDouble(json['BalQCount']),
      balWeight: _toDouble(json['BalWeight']),
      gstPer: _toDouble(json['GSTPer']),
      document: _parseList(json['Document'], DocumentModel.fromJson),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ItemUkeyID': itemUkeyID,
      'ItemGroupName': itemGroupName,
      'ItemName': itemName,
      'Alias': alias,
      'SKU': sku,
      'MRP': mrp,
      'SaleRateExcl': saleRateExcl,
      'BarcodeNo': barcodeNo,
      'Decription': decription,
      'IsActive': isActive,
      'IsReturnable': isReturnable,
      'Discount': discount,
      'BalQty': balQty,
      'BalQCount': balQCount,
      'BalWeight': balWeight,
      'GSTPer': gstPer,
      'Document': document.map((e) => e.toJson()).toList(),
    };
  }

  ItemDetail copyWith({
    String? itemUkeyID,
    String? itemGroupName,
    String? itemName,
    String? alias,
    String? sku,
    double? mrp,
    double? saleRateExcl,
    String? barcodeNo,
    String? decription,
    bool? isActive,
    bool? isReturnable,
    double? discount,
    double? balQty,
    double? balQCount,
    double? balWeight,
    double? gstPer,
    List<DocumentModel>? document,
  }) {
    return ItemDetail(
      itemUkeyID: itemUkeyID ?? this.itemUkeyID,
      itemGroupName: itemGroupName ?? this.itemGroupName,
      itemName: itemName ?? this.itemName,
      alias: alias ?? this.alias,
      sku: sku ?? this.sku,
      mrp: mrp ?? this.mrp,
      saleRateExcl: saleRateExcl ?? this.saleRateExcl,
      barcodeNo: barcodeNo ?? this.barcodeNo,
      decription: decription ?? this.decription,
      isActive: isActive ?? this.isActive,
      isReturnable: isReturnable ?? this.isReturnable,
      discount: discount ?? this.discount,
      balQty: balQty ?? this.balQty,
      balQCount: balQCount ?? this.balQCount,
      balWeight: balWeight ?? this.balWeight,
      gstPer: gstPer ?? this.gstPer,
      document: document ?? this.document,
    );
  }
}

/// Configuration entry returned in `MiniStoreSetting`.
class MiniStoreSetting {
  final String? settingId;
  final String? settingUkeyId;
  final String? companyUkeyID;
  final String? branchUkeyID;
  final String? settingKey;
  final String? settingValue;
  final String? ipAddress;
  final String? flag;
  final String? mode;
  final String? firmUkeyId;

  const MiniStoreSetting({
    this.settingId,
    this.settingUkeyId,
    this.companyUkeyID,
    this.branchUkeyID,
    this.settingKey,
    this.settingValue,
    this.ipAddress,
    this.flag,
    this.mode,
    this.firmUkeyId,
  });

  factory MiniStoreSetting.fromJson(Map<String, dynamic> json) {
    return MiniStoreSetting(
      settingId: _asString(json['SettingId']),
      settingUkeyId: _asString(json['SettingUkeyId']),
      companyUkeyID: _asString(json['CompanyUkeyID']),
      branchUkeyID: _asString(json['BranchUkeyID']),
      settingKey: _asString(json['SettingKey']),
      settingValue: _asString(json['SettingValue']),
      ipAddress: _asString(json['IpAddress']),
      flag: _asString(json['Flag']),
      mode: _asString(json['Mode']),
      firmUkeyId: _asString(json['FirmUkeyId']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'SettingId': settingId,
      'SettingUkeyId': settingUkeyId,
      'CompanyUkeyID': companyUkeyID,
      'BranchUkeyID': branchUkeyID,
      'SettingKey': settingKey,
      'SettingValue': settingValue,
      'IpAddress': ipAddress,
      'Flag': flag,
      'Mode': mode,
      'FirmUkeyId': firmUkeyId,
    };
  }

  MiniStoreSetting copyWith({
    String? settingId,
    String? settingUkeyId,
    String? companyUkeyID,
    String? branchUkeyID,
    String? settingKey,
    String? settingValue,
    String? ipAddress,
    String? flag,
    String? mode,
    String? firmUkeyId,
  }) {
    return MiniStoreSetting(
      settingId: settingId ?? this.settingId,
      settingUkeyId: settingUkeyId ?? this.settingUkeyId,
      companyUkeyID: companyUkeyID ?? this.companyUkeyID,
      branchUkeyID: branchUkeyID ?? this.branchUkeyID,
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      ipAddress: ipAddress ?? this.ipAddress,
      flag: flag ?? this.flag,
      mode: mode ?? this.mode,
      firmUkeyId: firmUkeyId ?? this.firmUkeyId,
    );
  }
}

/// Shared media/document attachment model used in `CompanyDetails.Document`,
/// `ItemDetails[*].Document`, and `Carousel`.
class DocumentModel {
  final String? docUkeyId;
  final String? fileName;
  final String? fileType;
  final String? type;
  final String? refUkeyId;

  const DocumentModel({
    this.docUkeyId,
    this.fileName,
    this.fileType,
    this.type,
    this.refUkeyId,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      docUkeyId: _asString(json['DocUkeyId']),
      fileName: _asString(json['FileName']),
      fileType: _asString(json['FileType']),
      type: _asString(json['Type']),
      refUkeyId: _asString(json['RefUkeyId']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'DocUkeyId': docUkeyId,
      'FileName': fileName,
      'FileType': fileType,
      'Type': type,
      'RefUkeyId': refUkeyId,
    };
  }

  DocumentModel copyWith({
    String? docUkeyId,
    String? fileName,
    String? fileType,
    String? type,
    String? refUkeyId,
  }) {
    return DocumentModel(
      docUkeyId: docUkeyId ?? this.docUkeyId,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      type: type ?? this.type,
      refUkeyId: refUkeyId ?? this.refUkeyId,
    );
  }
}
