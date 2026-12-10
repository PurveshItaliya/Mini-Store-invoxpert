// To parse this JSON data, do
//
//     final itemListModel = itemListModelFromJson(jsonString);

import 'dart:convert';

ItemListModel itemListModelFromJson(String str) => ItemListModel.fromJson(json.decode(str));

String itemListModelToJson(ItemListModel data) => json.encode(data.toJson());

class ItemListModel {
  bool success;
  String custId;
  CompanyDetails companyDetails;
  List<ItemDetail> itemDetails;
  List<MiniStoreSetting> miniStoreSetting;
  List<Carousel> carousel;

  ItemListModel({
    required this.success,
    required this.custId,
    required this.companyDetails,
    required this.itemDetails,
    required this.miniStoreSetting,
    required this.carousel,
  });

  factory ItemListModel.fromJson(Map<String, dynamic> json) => ItemListModel(
    success: json["success"] == true,
    custId: json["CustId"]?.toString() ?? '',
    companyDetails: json["CompanyDetails"] is Map<String, dynamic>
        ? CompanyDetails.fromJson(json["CompanyDetails"] as Map<String, dynamic>)
        : CompanyDetails.empty(),
    itemDetails: json["ItemDetails"] is List
        ? List<ItemDetail>.from(
            (json["ItemDetails"] as List).map(
              (x) => ItemDetail.fromJson(x as Map<String, dynamic>),
            ),
          )
        : [],
    miniStoreSetting: json["MiniStoreSetting"] is List
        ? List<MiniStoreSetting>.from(
            (json["MiniStoreSetting"] as List).map(
              (x) => MiniStoreSetting.fromJson(x as Map<String, dynamic>),
            ),
          )
        : [],
    carousel: json["Carousel"] is List
        ? List<Carousel>.from(
            (json["Carousel"] as List).map(
              (x) => Carousel.fromJson(x as Map<String, dynamic>),
            ),
          )
        : [],
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "CustId": custId,
    "CompanyDetails": companyDetails.toJson(),
    "ItemDetails": List<dynamic>.from(itemDetails.map((x) => x.toJson())),
    "MiniStoreSetting": List<dynamic>.from(miniStoreSetting.map((x) => x.toJson())),
    "Carousel": List<dynamic>.from(carousel.map((x) => x.toJson())),
  };
}

class Carousel {
  String docUkeyId;
  String fileName;
  String fileType;
  String type;
  String refUkeyId;

  Carousel({
    required this.docUkeyId,
    required this.fileName,
    required this.fileType,
    required this.type,
    required this.refUkeyId,
  });

  factory Carousel.fromJson(Map<String, dynamic> json) => Carousel(
    docUkeyId: json["DocUkeyId"]?.toString() ?? '',
    fileName: json["FileName"]?.toString() ?? '',
    fileType: json["FileType"]?.toString() ?? '',
    type: json["Type"]?.toString() ?? '',
    refUkeyId: json["RefUkeyId"]?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    "DocUkeyId": docUkeyId,
    "FileName": fileName,
    "FileType": fileType,
    "Type": type,
    "RefUkeyId": refUkeyId,
  };
}

class CompanyDetails {
  String companyUkeyId;
  String companyName;
  String companyMobile;
  String companyGstno;
  String companyAddress;
  String pincode;
  int companyStateCode;
  String stateName;
  String cityName;
  String companyEmailId;
  List<Carousel> document;

  CompanyDetails({
    required this.companyUkeyId,
    required this.companyName,
    required this.companyMobile,
    required this.companyGstno,
    required this.companyAddress,
    required this.pincode,
    required this.companyStateCode,
    required this.stateName,
    required this.cityName,
    required this.companyEmailId,
    required this.document,
  });

  factory CompanyDetails.empty() => CompanyDetails(
    companyUkeyId: '',
    companyName: '',
    companyMobile: '',
    companyGstno: '',
    companyAddress: '',
    pincode: '',
    companyStateCode: 0,
    stateName: '',
    cityName: '',
    companyEmailId: '',
    document: [],
  );

  factory CompanyDetails.fromJson(Map<String, dynamic> json) => CompanyDetails(
    companyUkeyId: json["CompanyUkeyId"]?.toString() ?? '',
    companyName: json["CompanyName"]?.toString() ?? '',
    companyMobile: json["CompanyMobile"]?.toString() ?? '',
    companyGstno: json["CompanyGstno"]?.toString() ?? '',
    companyAddress: json["CompanyAddress"]?.toString() ?? '',
    pincode: json["pincode"]?.toString() ?? '',
    companyStateCode: (json["CompanyStateCode"] as num?)?.toInt() ?? 0,
    stateName: json["StateName"]?.toString() ?? '',
    cityName: json["CityName"]?.toString() ?? '',
    companyEmailId: json["CompanyEmailId"]?.toString() ?? '',
    document: json["Document"] is List
        ? List<Carousel>.from(
            (json["Document"] as List).map(
              (x) => Carousel.fromJson(x as Map<String, dynamic>),
            ),
          )
        : [],
  );

  Map<String, dynamic> toJson() => {
    "CompanyUkeyId": companyUkeyId,
    "CompanyName": companyName,
    "CompanyMobile": companyMobile,
    "CompanyGstno": companyGstno,
    "CompanyAddress": companyAddress,
    "pincode": pincode,
    "CompanyStateCode": companyStateCode,
    "StateName": stateName,
    "CityName": cityName,
    "CompanyEmailId": companyEmailId,
    "Document": List<dynamic>.from(document.map((x) => x.toJson())),
  };
}

class ItemDetail {
  String itemUkeyId;
  String? itemGroupName;
  String itemName;
  String alias;
  String sku;
  int mrp;
  int saleRateExcl;
  String barcodeNo;
  String decription;
  bool isActive;
  bool? isReturnable;
  int? discount;
  int balQty;
  int balQCount;
  double balWeight;
  double gstPer;
  List<Carousel> document;

  ItemDetail({
    required this.itemUkeyId,
    required this.itemGroupName,
    required this.itemName,
    required this.alias,
    required this.sku,
    required this.mrp,
    required this.saleRateExcl,
    required this.barcodeNo,
    required this.decription,
    required this.isActive,
    required this.isReturnable,
    required this.discount,
    required this.balQty,
    required this.balQCount,
    required this.balWeight,
    required this.gstPer,
    required this.document,
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) => ItemDetail(
    itemUkeyId: json["ItemUkeyID"]?.toString() ?? '',
    itemGroupName: json["ItemGroupName"]?.toString(),
    itemName: json["ItemName"]?.toString() ?? '',
    alias: json["Alias"]?.toString() ?? '',
    sku: json["SKU"]?.toString() ?? '',
    mrp: (json["MRP"] as num?)?.toInt() ?? 0,
    saleRateExcl: (json["SaleRateExcl"] as num?)?.toInt() ?? 0,
    barcodeNo: json["BarcodeNo"]?.toString() ?? '',
    decription: json["Decription"]?.toString() ?? '',
    isActive: json["IsActive"] == true,
    isReturnable: json["IsReturnable"] as bool?,
    discount: (json["Discount"] as num?)?.toInt(),
    balQty: (json["BalQty"] as num?)?.toInt() ?? 0,
    balQCount: (json["BalQCount"] as num?)?.toInt() ?? 0,
    balWeight: (json["BalWeight"] as num?)?.toDouble() ?? 0.0,
    gstPer: (json["GSTPer"] as num?)?.toDouble() ?? 0.0,
    document: json["Document"] is List
        ? List<Carousel>.from(
            (json["Document"] as List).map(
              (x) => Carousel.fromJson(x as Map<String, dynamic>),
            ),
          )
        : [],
  );

  Map<String, dynamic> toJson() => {
    "ItemUkeyID": itemUkeyId,
    "ItemGroupName": itemGroupName,
    "ItemName": itemName,
    "Alias": alias,
    "SKU": sku,
    "MRP": mrp,
    "SaleRateExcl": saleRateExcl,
    "BarcodeNo": barcodeNo,
    "Decription": decription,
    "IsActive": isActive,
    "IsReturnable": isReturnable,
    "Discount": discount,
    "BalQty": balQty,
    "BalQCount": balQCount,
    "BalWeight": balWeight,
    "GSTPer": gstPer,
    "Document": List<dynamic>.from(document.map((x) => x.toJson())),
  };
}

class MiniStoreSetting {
  String settingId;
  String settingUkeyId;
  String companyUkeyId;
  String branchUkeyId;
  String settingKey;
  String settingValue;
  String ipAddress;
  String flag;
  String mode;
  String firmUkeyId;

  MiniStoreSetting({
    required this.settingId,
    required this.settingUkeyId,
    required this.companyUkeyId,
    required this.branchUkeyId,
    required this.settingKey,
    required this.settingValue,
    required this.ipAddress,
    required this.flag,
    required this.mode,
    required this.firmUkeyId,
  });

  factory MiniStoreSetting.fromJson(Map<String, dynamic> json) => MiniStoreSetting(
    settingId: json["SettingId"]?.toString() ?? '',
    settingUkeyId: json["SettingUkeyId"]?.toString() ?? '',
    companyUkeyId: json["CompanyUkeyID"]?.toString() ?? '',
    branchUkeyId: json["BranchUkeyID"]?.toString() ?? '',
    settingKey: json["SettingKey"]?.toString() ?? '',
    settingValue: json["SettingValue"]?.toString() ?? '',
    ipAddress: json["IpAddress"]?.toString() ?? '',
    flag: json["Flag"]?.toString() ?? '',
    mode: json["Mode"]?.toString() ?? '',
    firmUkeyId: json["FirmUkeyId"]?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    "SettingId": settingId,
    "SettingUkeyId": settingUkeyId,
    "CompanyUkeyID": companyUkeyId,
    "BranchUkeyID": branchUkeyId,
    "SettingKey": settingKey,
    "SettingValue": settingValue,
    "IpAddress": ipAddress,
    "Flag": flag,
    "Mode": mode,
    "FirmUkeyId": firmUkeyId,
  };
}
