// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/constants/app_icons.dart';
import 'package:mini_store_application/core/constants/app_strings.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_app_bar.dart';

import 'my_profile_controller.dart';
import 'widgets/auth_dialogs.dart';
import 'widgets/order_history_view.dart';

/// My Profile tab screen with clean ListTile navigation for Profile Details,
/// Order History, and Company Switcher, plus optional Sign In / Sign Up.
class MyProfileScreen extends GetView<MyProfileController> {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: AppStrings.navMyProfile),
      body: Obx(() {
        final isLoggedIn = controller.isLoggedIn;
        final user = controller.currentUser;
        final primary = ThemeController.to.primaryColor.value;
        final primaryLight = ThemeController.to.primaryLightColor;
        final primaryFg = ThemeController.to.primaryForegroundColor;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isLoggedIn)
                _GuestAuthCard(
                  primary: primary,
                  primaryLight: primaryLight,
                  primaryFg: primaryFg,
                  onSignIn: () => AuthDialogs.showSignIn(context, controller),
                  onSignUp: () => AuthDialogs.showSignUp(context, controller),
                )
              else
                _AuthenticatedSummaryCard(
                  accountName: user?.accountName ?? 'Customer',
                  email: user?.email ?? '',
                  mobile: user?.mobile1 ?? '',
                  primary: primary,
                  primaryFg: primaryFg,
                ),
              const SizedBox(height: 14),

              // ── Profile Menu ListTiles ─────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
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
                  children: [
                    if (isLoggedIn) ...[
                      _ProfileMenuTile(
                        icon: AppIcons.profileInactive,
                        title: 'My Profile',
                        subtitle: 'View personal details & saved address',
                        primary: primary,
                        primaryLight: primaryLight,
                        onTap: () => Get.to(
                          () => _ProfileDetailsPage(controller: controller),
                        ),
                      ),
                      _tileDivider(),
                      _ProfileMenuTile(
                        icon: AppIcons.orderInactive,
                        title: 'My Orders',
                        subtitle: 'Track and review your order history',
                        primary: primary,
                        primaryLight: primaryLight,
                        onTap: () {
                          controller.fetchOrderHistory();
                          Get.to(() => const OrderHistoryPage());
                        },
                      ),
                      _tileDivider(),
                    ],
                    _ProfileMenuTile(
                      icon: AppIcons.store,
                      title: 'Change Company',
                      subtitle: 'Temporary testing option',
                      primary: primary,
                      primaryLight: primaryLight,
                      onTap: () => _showChangeCompanySheet(context, controller),
                    ),
                    if (isLoggedIn) ...[
                      _tileDivider(),
                      _ProfileMenuTile(
                        icon: Icons.logout_rounded,
                        title: 'Logout',
                        subtitle: 'Sign out of your account',
                        primary: AppColors.toastErrorIcon,
                        primaryLight: AppColors.toastErrorBg,
                        isDestructive: true,
                        onTap: controller.logout,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _tileDivider() {
    return Divider(
      height: 1,
      indent: 62,
      endIndent: 16,
      color: AppColors.borderLight.withValues(alpha: 0.7),
    );
  }

  void _showChangeCompanySheet(
    BuildContext context,
    MyProfileController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Obx(() {
          final selectedId = controller.selectedCompanyUkeyId.value;
          final companyList = controller.companies;
          final isRefreshing = controller.isRefreshing.value;
          final primary = ThemeController.to.primaryColor.value;
          final primaryLight = ThemeController.to.primaryLightColor;

          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Change Company',
                              style: GoogleFonts.lato(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Temporary testing option',
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: isRefreshing
                            ? null
                            : controller.refreshCompanyData,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: primaryLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isRefreshing)
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: primary,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.refresh_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                              const SizedBox(width: 6),
                              Text(
                                isRefreshing ? 'Refreshing...' : 'Refresh',
                                style: GoogleFonts.lato(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: companyList.any(
                      (c) => c.companyUkeyId.trim() == selectedId,
                    )
                        ? selectedId
                        : null,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Select Company',
                      labelStyle: GoogleFonts.lato(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.scaffoldBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.borderLight,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.borderLight,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primary, width: 1.4),
                      ),
                    ),
                    items: companyList
                        .map(
                          (company) => DropdownMenuItem<String>(
                            value: company.companyUkeyId.trim(),
                            child: Text(
                              company.companyName.isNotEmpty
                                  ? company.companyName
                                  : company.companyUkeyId,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.lato(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: isRefreshing
                        ? null
                        : (val) async {
                            await controller.onCompanyChanged(val);
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          },
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }
}

class _GuestAuthCard extends StatelessWidget {
  final Color primary;
  final Color primaryLight;
  final Color primaryFg;
  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  const _GuestAuthCard({
    required this.primary,
    required this.primaryLight,
    required this.primaryFg,
    required this.onSignIn,
    required this.onSignUp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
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
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(AppIcons.profileActive, size: 32, color: primary),
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in or create an account to view your profile, saved address, and order history.',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(
              fontSize: 13,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onSignIn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Sign In',
                      style: GoogleFonts.lato(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: onSignUp,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: BorderSide(color: primary, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Sign Up',
                      style: GoogleFonts.lato(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthenticatedSummaryCard extends StatelessWidget {
  final String accountName;
  final String email;
  final String mobile;
  final Color primary;
  final Color primaryFg;

  const _AuthenticatedSummaryCard({
    required this.accountName,
    required this.email,
    required this.mobile,
    required this.primary,
    required this.primaryFg,
  });

  @override
  Widget build(BuildContext context) {
    final initial = accountName.trim().isNotEmpty
        ? accountName.trim().characters.first.toUpperCase()
        : 'U';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.textDark.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: primary,
            child: Text(
              initial,
              style: GoogleFonts.lato(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: primaryFg,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  accountName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lato(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.lato(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                if (mobile.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    mobile,
                    style: GoogleFonts.lato(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color primary;
  final Color primaryLight;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.primaryLight,
    this.isDestructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: primaryLight,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 20, color: primary),
      ),
      title: Text(
        title,
        style: GoogleFonts.lato(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: isDestructive ? AppColors.toastErrorIcon : AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.lato(fontSize: 12, color: AppColors.textMuted),
      ),
      trailing: Icon(
        AppIcons.chevronRight,
        size: 20,
        color: isDestructive ? AppColors.toastErrorIcon : AppColors.textMuted,
      ),
    );
  }
}

class _ProfileDetailsPage extends StatelessWidget {
  final MyProfileController controller;

  const _ProfileDetailsPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const CommonAppBar(title: 'My Profile'),
      body: Obx(() {
        final primary = ThemeController.to.primaryColor.value;
        final isLoading = controller.isLoadingProfile.value;
        final stateList = controller.states;
        final selectedStateId = controller.profileStateId.value;
        final cityList = controller.citiesForState(selectedStateId);
        final selectedCityId = controller.profileCityId.value;

        return RefreshIndicator(
          color: primary,
          onRefresh: controller.fetchAccountProfile,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Account Details',
                        style: GoogleFonts.lato(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                      if (isLoading)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _ProfileField(
                    label: 'Account Name *',
                    controller: controller.accountNameCtrl,
                    primary: primary,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileField(
                          label: 'Mobile Number *',
                          controller: controller.mobileCtrl,
                          primary: primary,
                          readOnly: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileField(
                          label: 'Email Address',
                          controller: controller.emailCtrl,
                          primary: primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    label: 'Address 1 *',
                    controller: controller.address1Ctrl,
                    primary: primary,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileField(
                          label: 'Address 2',
                          controller: controller.address2Ctrl,
                          hint: 'Enter Address 2',
                          primary: primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ProfileField(
                          label: 'Address 3',
                          controller: controller.address3Ctrl,
                          hint: 'Enter Address 3',
                          primary: primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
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
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            DropdownButtonFormField<int>(
                              value: stateList.any(
                                (s) => s.stateId == selectedStateId,
                              )
                                  ? selectedStateId
                                  : null,
                              isExpanded: true,
                              decoration: _profileInputDeco(
                                'Select State',
                                primary,
                              ),
                              items: stateList
                                  .map(
                                    (s) => DropdownMenuItem<int>(
                                      value: s.stateId,
                                      child: Text(
                                        s.stateName,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.lato(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                controller.profileStateId.value = val;
                                controller.profileCityId.value = null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'City *',
                              style: GoogleFonts.lato(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            DropdownButtonFormField<int>(
                              value: cityList.any(
                                (c) => c.cityId == selectedCityId,
                              )
                                  ? selectedCityId
                                  : null,
                              isExpanded: true,
                              decoration: _profileInputDeco(
                                'Select City',
                                primary,
                              ),
                              items: cityList
                                  .map(
                                    (c) => DropdownMenuItem<int>(
                                      value: c.cityId,
                                      child: Text(
                                        c.cityName,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.lato(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  controller.profileCityId.value = val,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    label: 'Pincode *',
                    controller: controller.pincodeCtrl,
                    primary: primary,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: controller.isUpdatingProfile.value
                                ? null
                                : controller.updateProfileDetails,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor:
                                  ThemeController.to.primaryForegroundColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: controller.isUpdatingProfile.value
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: ThemeController
                                          .to
                                          .primaryForegroundColor,
                                    ),
                                  )
                                : Text(
                                    'Update Details',
                                    style: GoogleFonts.lato(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: controller.isUpdatingProfile.value
                              ? null
                              : controller.resetProfileForm,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.toastErrorIcon,
                            side: const BorderSide(
                              color: AppColors.toastErrorBorder,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Reset',
                            style: GoogleFonts.lato(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Color primary;
  final String? hint;
  final bool readOnly;

  const _ProfileField({
    required this.label,
    required this.controller,
    required this.primary,
    this.hint,
    this.readOnly = false,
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
            color: primary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          readOnly: readOnly,
          style: GoogleFonts.lato(fontSize: 13, color: AppColors.textDark),
          decoration: _profileInputDeco(hint ?? '', primary, filled: readOnly),
        ),
      ],
    );
  }
}

InputDecoration _profileInputDeco(
  String hint,
  Color primary, {
  bool filled = false,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.lato(fontSize: 12.5, color: AppColors.textMuted),
    filled: filled,
    fillColor: filled ? AppColors.scaffoldBg : AppColors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
  );
}
