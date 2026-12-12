// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/network/api_service.dart';
import 'package:mini_store_application/core/services/auth_service.dart';
import 'package:mini_store_application/core/services/store_service.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/screens/home/home_controller.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';

import 'order_success_screen.dart';

/// Checkout screen displaying Customer Details, Bill Summary, and `Order Place`
/// action which fetches the next VoucherNo and posts `addUpdateTransaction`.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  int? _selectedStateId;
  int? _selectedCityId;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.to.currentUser.value;
    final profileCtrl = Get.find<MyProfileController>();
    profileCtrl.fetchStatesAndCities();

    _nameCtrl.text = user?.accountName ?? profileCtrl.accountNameCtrl.text;
    _mobileCtrl.text = user?.mobile1 ?? profileCtrl.mobileCtrl.text;
    _emailCtrl.text = user?.email ?? profileCtrl.emailCtrl.text;
    _addressCtrl.text = user?.address ?? profileCtrl.address1Ctrl.text;
    _pincodeCtrl.text = user?.pincode ?? profileCtrl.pincodeCtrl.text;
    _selectedStateId = (user?.stateId ?? 0) > 0
        ? user!.stateId
        : profileCtrl.profileStateId.value;
    _selectedCityId = (user?.cityId ?? 0) > 0
        ? user!.cityId
        : profileCtrl.profileCityId.value;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_isPlacingOrder) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final homeCtrl = Get.find<HomeController>();
    final profileCtrl = Get.find<MyProfileController>();
    final api = Get.find<ApiService>();
    final user = AuthService.to.currentUser.value;
    final entries = homeCtrl.cartItems;

    if (entries.isEmpty) {
      CommonToast.error(message: 'Your cart is empty');
      return;
    }

    setState(() => _isPlacingOrder = true);
    try {
      final companyUkeyId = user?.companyUkeyId.isNotEmpty == true
          ? user!.companyUkeyId
          : profileCtrl.effectiveCompanyUkeyId;
      final branchUkeyId = user?.branchUkeyId.isNotEmpty == true
          ? user!.branchUkeyId
          : '9d71e92c-6003-4221-9373-656097df0a01';
      final firmUkeyId = user?.firmUkeyId ?? '';
      final accountUkeyId = user?.accountUkeyId ?? '';
      final finYear = StoreService.to.finYear.value.trim().isNotEmpty
          ? StoreService.to.finYear.value.trim()
          : StoreService.computeCurrentFinYear();

      // 1. Fetch next VoucherNo
      final voucherRes = await api.get<dynamic>(
        ApiEndpoints.voucherNoAddOn(
          companyUkeyId: companyUkeyId,
          branchUkeyId: branchUkeyId,
          finYear: finYear,
        ),
        enableLogging: kDebugMode,
      );

      var voucherNo = '';
      if (voucherRes.isSuccess && voucherRes.data != null) {
        final raw = voucherRes.data is String
            ? jsonDecode(voucherRes.data as String)
            : voucherRes.data;
        if (raw is Map<String, dynamic>) {
          voucherNo = (raw['VoucherNo'] ?? '').toString().trim();
        }
      }

      if (voucherNo.isEmpty) {
        CommonToast.error(
          message:
              voucherRes.error?.message ?? 'Unable to generate order voucher no.',
        );
        return;
      }

      // 2. Build TransactionMast + StockDetails payload
      final now = DateTime.now();
      final todayStr =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final ts = now.millisecondsSinceEpoch;
      final transactionUkeyId =
          '${_randAlphaNum(3)}-${_randAlphaNum(8)}-SalesOrder-$ts';

      final totalAmount = homeCtrl.totalCartAmount.toDouble();
      final totalQty = entries.fold<int>(0, (sum, e) => sum + e.value);
      final totalAmountStr = totalAmount.toStringAsFixed(2);
      final totalQtyStr = totalQty.toDouble().toStringAsFixed(2);

      final stockDetails = <Map<String, dynamic>>[];
      for (var i = 0; i < entries.length; i++) {
        final item = entries[i].key;
        final qty = entries[i].value;
        final rate = item.saleRateExcl;
        final lineAmtStr = (rate * qty).toDouble().toStringAsFixed(2);
        final detailTs = ts + i;

        stockDetails.add({
          'StockDetailsUkeyId':
              '${_randAlphaNum(3)}-${_randAlphaNum(8)}-SalesOrder-$detailTs',
          'TransactionUkeyId': transactionUkeyId,
          'Finyear': finYear,
          'CompanyUkeyID': companyUkeyId,
          'BranchUkeyID': branchUkeyId,
          'TransMode': 'SalesOrder',
          'StockType': 'SalesOrder',
          'SrNo': i + 1,
          'BarcodeNo': item.barcodeNo,
          'ItemGroupUkeyId': '',
          'ItemUkeyID': item.itemUkeyId,
          'Item2': '',
          'ItemDescription': item.itemName,
          'ItemNote': '',
          'HSNCode': '',
          'UOM': '',
          'Qty': qty,
          'QCount': 0,
          'Weight': 0,
          'Rate': rate,
          'GrosssAmt': lineAmtStr,
          'AddPer': 0,
          'AddAmt': '0.00',
          'LessPer': 0,
          'LessAmt': '0.00',
          'TaxableAmt': lineAmtStr,
          'GSTPer': '0.00',
          'GSTAmt': '0.00',
          'CessPer': 0,
          'Cess': '0.00',
          'CGSTPer': '0.00',
          'CGST': '0.00',
          'SGSTPer': '0.00',
          'SGST': '0.00',
          'IGSTPer': '0.00',
          'IGST': '0.00',
          'TDSPer': 0,
          'TDSAmt': '0.00',
          'TCSPer': 0,
          'TCSAmt': '0.00',
          'NetAmt': lineAmtStr,
          'QtyType': '',
          'RefTransactionUkeyId': '',
          'RefTransmode': '',
          'LotNo': '',
          'MachinNo': '',
          'Tpm': '',
          'Twist': '',
          'Grade': '',
          'RateWithTax': '',
          'Filament': '',
          'Discount': 0,
          'DiscountAmount': 0,
          'Freight': '0.00',
          'FreightCalculation': '',
          'FreightAmount': '0.00',
          'InclRate': '',
          'Size': '',
          'DesignNo': '',
          'RecQCount': '',
          'RecQnty': '',
          'RecWeight': '',
          'WasteQCount': '',
          'WasteQnty': '',
          'WasteWeght': '',
          'SchPer': '',
          'SchAmt': '0.00',
          'Denier': '',
          'Panno': '',
          'Tare': '',
          'Mode': '',
        });
      }

      final payload = {
        'Flag': 'A',
        'TransactionMast': {
          'TransactionUkeyId': transactionUkeyId,
          'Finyear': finYear,
          'CompanyUkeyID': companyUkeyId,
          'BranchUkeyID': branchUkeyId,
          'FirmUkeyId': firmUkeyId,
          'DepartmentUkeyID': '',
          'TransMode': 'SalesOrder',
          'VoucherNo': voucherNo,
          'VoucherDate': todayStr,
          'CashCredit': '',
          'AlertType': 'Default',
          'Remarks2': '',
          'Remarks3': '',
          'isAudit': false,
          'DocNo': '',
          'DocDate': todayStr,
          'DueDays': 0,
          'DueDate': todayStr,
          'RefVoucherNo': 0,
          'refVoucherDate': '',
          'Remarks': '',
          'BookUkeyID': '1',
          'AccountUkeyId': accountUkeyId,
          'Prefix': '',
          'Suffix': '',
          'TotGrossAmt': totalAmountStr,
          'TotTaxableAmt': totalAmountStr,
          'TotAddLessTotal': '0.00',
          'CGSTPer': '0.00',
          'TotCGSTAmt': '0.00',
          'SGSTPer': '0.00',
          'TotSGSTAmt': '0.00',
          'IGSTPer': '0.00',
          'TotIGSTAmt': '0.00',
          'CessPer': '0.00',
          'TotCessAmt': '0.00',
          'TotGSTAmt': '0.00',
          'TDSPer': '0.00',
          'TotTDSAmt': '0.00',
          'TCSPer': '0.00',
          'TotTCSAmt': '0.00',
          'TotAddCess': '0.00',
          'TotNetAmt': totalAmountStr,
          'CurNetAmt': 0,
          'RoundOffAmt': '0.00',
          'TotCount': '0.00',
          'TotalWeight': '0.00',
          'TotalQty': totalQtyStr,
          'IsReverseCharge': false,
          'InvoiceType': 'REGULAR',
          'CurrencyRate': 0,
          'CurrencyName': '',
          'PaymentStatus': '',
          'PartReceiveAmt': 0,
          'IsActive': true,
          'AgentUkeyId': '',
          'SalesPersionUkeyID': '',
          'SalesManperAmt': '0.00',
          'AgentPerAmt': '0.00',
          'SalesmanPer': '0.00',
          'AgnetPer': '0.00',
          'isMessage': false,
          'MsgType': '',
          'msgStatus': '',
          'Status': '',
          'TrackingStatus': '',
          'DeviceType': AuthService.deviceType,
          'PlaceOfSupply': '',
          'MachinDateTime': '',
          'IsReturnable': false,
          'ProcessUkeyID': '',
          'Priority': '',
          'EinvIRN': '',
          'QrCode': '',
          'AckNo': '',
          'AckDate': '',
          'InvoiceStatus': 'Pending',
          'ProcessName': '',
          'ShiftUkeyId': '',
          'UserUkeyId': '',
          'IsPOS': false,
          'RefTransMode': '',
          'CashReceiptPayUkeyID': '',
          'CashBookUkeyid': '',
          'CashAmt': '',
          'BankReceiptPayUkeyID': '',
          'BankBookUkeyid': '',
          'BankAmt': '',
          'IsPassReceipt': false,
          'LedgerEffect': true,
          'StockEffect': true,
          'ExpectDate': '',
          'CompleteDate': '',
        },
        'StockDetails': stockDetails,
        'Stockinfos': const <dynamic>[],
        'AddLessDtlses': const <dynamic>[],
      };

      // 3. Post order
      final orderRes = await api.post<dynamic>(
        ApiEndpoints.addUpdateTransaction,
        data: payload,
        enableLogging: kDebugMode,
      );

      if (orderRes.isSuccess && orderRes.data != null) {
        final raw = orderRes.data is String
            ? jsonDecode(orderRes.data as String)
            : orderRes.data;
        if (raw is Map<String, dynamic> && raw['success'] == true) {
          homeCtrl.clearCart();
          profileCtrl.fetchOrderHistory();
          if (mounted) {
            Get.off(
              () => OrderSuccessScreen(
                voucherNo: voucherNo,
                netAmount: totalAmount,
                totalQty: totalQty,
              ),
            );
          }
          return;
        }
        final msg = (raw is Map ? raw['message'] : null) ?? 'Order failed';
        CommonToast.error(message: msg.toString());
        return;
      }

      CommonToast.error(
        message: orderRes.error?.message ?? 'Unable to place order',
      );
    } catch (_) {
      CommonToast.error(message: 'Unable to place order. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isPlacingOrder = false);
      }
    }
  }

  String _randAlphaNum(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random();
    return List.generate(length, (_) => chars[rand.nextInt(chars.length)])
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final homeCtrl = Get.find<HomeController>();
    final profileCtrl = Get.find<MyProfileController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: 'Checkout'),
      body: Obx(() {
        final primary = ThemeController.to.primaryColor.value;
        final primaryLight = ThemeController.to.primaryLightColor;
        final primaryFg = ThemeController.to.primaryForegroundColor;
        final stateList = profileCtrl.states;
        final cityList = profileCtrl.citiesForState(_selectedStateId);
        final totalAmount = homeCtrl.totalCartAmount.toDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Customer Details Card ────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textDark.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customer Details',
                        style: GoogleFonts.lato(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Please enter your contact info and address to complete your order.',
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: AppColors.borderLight.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 12),
                      _SectionHeader(
                        icon: Icons.person_outline_rounded,
                        title: 'Contact Information',
                        primary: primary,
                        primaryLight: primaryLight,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _CheckoutField(
                              label: 'Full Name *',
                              controller: _nameCtrl,
                              primary: primary,
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Required'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _CheckoutField(
                              label: 'Mobile Number *',
                              controller: _mobileCtrl,
                              keyboardType: TextInputType.phone,
                              primary: primary,
                              validator: (v) =>
                                  (v == null || v.trim().length < 10)
                                      ? 'Required'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _CheckoutField(
                        label: 'Email Address *',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        primary: primary,
                        validator: (v) =>
                            (v == null || !v.trim().contains('@'))
                                ? 'Valid email'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      Divider(
                        height: 1,
                        color: AppColors.borderLight.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 12),
                      _SectionHeader(
                        icon: Icons.location_on_outlined,
                        title: 'Address',
                        primary: primary,
                        primaryLight: primaryLight,
                      ),
                      const SizedBox(height: 12),
                      _CheckoutField(
                        label: 'Street Address / Landmark *',
                        controller: _addressCtrl,
                        maxLines: 2,
                        primary: primary,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'State *',
                                  style: GoogleFonts.lato(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                DropdownButtonFormField<int>(
                                  value: stateList.any(
                                    (s) => s.stateId == _selectedStateId,
                                  )
                                      ? _selectedStateId
                                      : null,
                                  isExpanded: true,
                                  decoration: _checkoutInputDeco(
                                    'State',
                                    primary,
                                  ),
                                  items: stateList
                                      .map(
                                        (s) => DropdownMenuItem<int>(
                                          value: s.stateId,
                                          child: Text(
                                            s.stateName,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.lato(
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedStateId = val;
                                      _selectedCityId = null;
                                    });
                                  },
                                  validator: (v) =>
                                      v == null ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'City *',
                                  style: GoogleFonts.lato(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                DropdownButtonFormField<int>(
                                  value: cityList.any(
                                    (c) => c.cityId == _selectedCityId,
                                  )
                                      ? _selectedCityId
                                      : null,
                                  isExpanded: true,
                                  decoration: _checkoutInputDeco(
                                    'City',
                                    primary,
                                  ),
                                  items: cityList
                                      .map(
                                        (c) => DropdownMenuItem<int>(
                                          value: c.cityId,
                                          child: Text(
                                            c.cityName,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.lato(
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedCityId = val),
                                  validator: (v) =>
                                      v == null ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _CheckoutField(
                              label: 'Pincode *',
                              controller: _pincodeCtrl,
                              keyboardType: TextInputType.number,
                              primary: primary,
                              validator: (v) =>
                                  (v == null || v.trim().length < 4)
                                      ? 'Required'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Bill Summary Card ────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textDark.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bill Summary',
                        style: GoogleFonts.lato(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _BillRow(
                        label: 'Gross amount',
                        value: totalAmount.toStringAsFixed(2),
                        valueColor: primary,
                      ),
                      const SizedBox(height: 6),
                      _BillRow(
                        label: 'Taxable amount',
                        value: totalAmount.toStringAsFixed(2),
                        valueColor: primary,
                      ),
                      const SizedBox(height: 6),
                      _BillRow(
                        label: 'Total Tax Amount',
                        value: '0.00',
                        valueColor: primary,
                      ),
                      const SizedBox(height: 10),
                      Divider(
                        height: 1,
                        color: AppColors.borderLight.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Net Amount',
                            style: GoogleFonts.lato(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            '₹${totalAmount.toStringAsFixed(2)}',
                            style: GoogleFonts.lato(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // ── Order Place CTA ──────────────────────────────
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isPlacingOrder ? null : _placeOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isPlacingOrder
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: primaryFg,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Order Place',
                                style: GoogleFonts.lato(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: primaryFg,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: primaryFg,
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _isPlacingOrder ? null : Get.back,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  label: Text(
                    'Back to Shop',
                    style: GoogleFonts.lato(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color primary;
  final Color primaryLight;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.primary,
    required this.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: primary),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.lato(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: primary,
          ),
        ),
      ],
    );
  }
}

class _CheckoutField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color primary;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _CheckoutField({
    required this.label,
    required this.controller,
    required this.primary,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: GoogleFonts.lato(fontSize: 13, color: AppColors.textDark),
          decoration: _checkoutInputDeco('', primary),
        ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _BillRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.lato(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

InputDecoration _checkoutInputDeco(String hint, Color primary) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.lato(fontSize: 12.5, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.scaffoldBg.withValues(alpha: 0.65),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.borderLight),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.borderLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: primary, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.toastErrorIcon),
    ),
  );
}

