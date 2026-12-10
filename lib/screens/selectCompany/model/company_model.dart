/// Company details model used for company selection and API context.
class CompanyModel {
  final String custId;
  final String companyUkeyId;
  final String companyName;
  final String companyMobile;
  final String companyGstno;
  final String companyAddress;
  final String pincode;
  final int companyStateCode;
  final String stateName;
  final String cityName;
  final String companyEmailId;

  const CompanyModel({
    required this.custId,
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
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
    custId: json['CustId']?.toString() ?? '',
    companyUkeyId: json['CompanyUkeyId']?.toString() ?? '',
    companyName: json['CompanyName']?.toString() ?? '',
    companyMobile: json['CompanyMobile']?.toString() ?? '',
    companyGstno: json['CompanyGstno']?.toString() ?? '',
    companyAddress: json['CompanyAddress']?.toString() ?? '',
    pincode: json['pincode']?.toString() ?? '',
    companyStateCode: (json['CompanyStateCode'] as num?)?.toInt() ?? 0,
    stateName: json['StateName']?.toString() ?? '',
    cityName: json['CityName']?.toString() ?? '',
    companyEmailId: json['CompanyEmailId']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'CustId': custId,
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
  };
}

