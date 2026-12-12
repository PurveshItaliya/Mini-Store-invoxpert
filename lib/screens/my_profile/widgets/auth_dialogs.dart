// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_store_application/core/constants/app_colors.dart';
import 'package:mini_store_application/core/theme/theme_controller.dart';
import 'package:mini_store_application/core/widgets/common_toast.dart';
import 'package:mini_store_application/screens/my_profile/my_profile_controller.dart';

/// Modal dialogs for optional customer Sign In and Sign Up, matching the
/// web storefront design and adapting dynamically to [ThemeController].
class AuthDialogs {
  AuthDialogs._();

  static Future<bool> showSignIn(
    BuildContext context,
    MyProfileController controller,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _SignInDialog(controller: controller),
    );
    return result == true;
  }

  static Future<bool> showSignUp(
    BuildContext context,
    MyProfileController controller,
  ) async {
    controller.fetchStatesAndCities();
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _SignUpDialog(controller: controller),
    );
    return result == true;
  }
}

class _SignInDialog extends StatefulWidget {
  final MyProfileController controller;

  const _SignInDialog({required this.controller});

  @override
  State<_SignInDialog> createState() => _SignInDialogState();
}

class _SignInDialogState extends State<_SignInDialog> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await widget.controller.signIn(
      username: _usernameCtrl.text,
      password: _passwordCtrl.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final primary = ThemeController.to.primaryColor.value;
      final primaryFg = ThemeController.to.primaryForegroundColor;
      final isSubmitting = widget.controller.isAuthSubmitting.value;

      return Dialog(
        backgroundColor: AppColors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed:
                        isSubmitting ? null : () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Text(
                  'Sign In',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enjoy a Seamless Shopping Experience with Us.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: primary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 20),
                _FieldLabel(label: 'Username', requiredField: true),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _usernameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration('Enter Username', primary),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                _FieldLabel(label: 'Password', requiredField: true),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: _inputDecoration('Enter Password', primary).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 19,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: isSubmitting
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
                                'Sign In',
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
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: GoogleFonts.lato(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: isSubmitting
                          ? null
                          : () {
                              Navigator.pop(context, false);
                              AuthDialogs.showSignUp(
                                context,
                                widget.controller,
                              );
                            },
                      child: Text(
                        'Sign up',
                        style: GoogleFonts.lato(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: primary,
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
    });
  }
}

class _SignUpDialog extends StatefulWidget {
  final MyProfileController controller;

  const _SignUpDialog({required this.controller});

  @override
  State<_SignUpDialog> createState() => _SignUpDialogState();
}

class _SignUpDialogState extends State<_SignUpDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _address1Ctrl = TextEditingController();
  final _address2Ctrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  bool _obscurePassword = true;
  int? _selectedStateId;
  int? _selectedCityId;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _mobileCtrl.dispose();
    _emailCtrl.dispose();
    _address1Ctrl.dispose();
    _address2Ctrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final state = widget.controller.states.firstWhereOrNull(
      (s) => s.stateId == _selectedStateId,
    );
    final city = widget.controller.cities.firstWhereOrNull(
      (c) => c.cityId == _selectedCityId,
    );

    if (state == null || city == null) {
      CommonToast.error(message: 'Please select State and City');
      return;
    }

    final ok = await widget.controller.registerAccount(
      name: _nameCtrl.text,
      username: _usernameCtrl.text,
      password: _passwordCtrl.text,
      mobile: _mobileCtrl.text,
      email: _emailCtrl.text,
      address1: _address1Ctrl.text,
      address2: _address2Ctrl.text,
      state: state,
      city: city,
      pincode: _pincodeCtrl.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final primary = ThemeController.to.primaryColor.value;
      final primaryFg = ThemeController.to.primaryForegroundColor;
      final isSubmitting = widget.controller.isAuthSubmitting.value;
      final isLoadingStates = widget.controller.isLoadingStates.value;
      final stateList = widget.controller.states;
      final cityList = widget.controller.citiesForState(_selectedStateId);

      return Dialog(
        backgroundColor: AppColors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed:
                        isSubmitting ? null : () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Text(
                  'Sign Up',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Enjoy a Seamless Shopping Experience with Us.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),

                _FieldLabel(label: 'Name', requiredField: true),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration('Enter Name', primary),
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
                          _FieldLabel(label: 'Username', requiredField: true),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _usernameCtrl,
                            textInputAction: TextInputAction.next,
                            decoration:
                                _inputDecoration('Enter Username', primary),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: 'Password', requiredField: true),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            decoration:
                                _inputDecoration('Enter Password', primary)
                                    .copyWith(
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: 'Mobile No.', requiredField: true),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _mobileCtrl,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            decoration:
                                _inputDecoration('Enter Mobile No.', primary),
                            validator: (v) => (v == null || v.trim().length < 10)
                                ? 'Valid mobile'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: 'Email', requiredField: true),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration:
                                _inputDecoration('Enter Email', primary),
                            validator: (v) => (v == null ||
                                    !v.trim().contains('@'))
                                ? 'Valid email'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _FieldLabel(
                  label: 'Street Address / Landmark',
                  requiredField: true,
                ),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _address1Ctrl,
                  maxLines: 2,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    'Flat / House No., Building Name, Street, Area, Landmark',
                    primary,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),

                _FieldLabel(label: 'Address 2', requiredField: false),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _address2Ctrl,
                  maxLines: 2,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration('Address 2', primary),
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: 'State', requiredField: true),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<int>(
                            value: stateList.any(
                              (s) => s.stateId == _selectedStateId,
                            )
                                ? _selectedStateId
                                : null,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              isLoadingStates ? 'Loading...' : 'Select State',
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
                              setState(() {
                                _selectedStateId = val;
                                _selectedCityId = null;
                              });
                            },
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FieldLabel(label: 'City', requiredField: true),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<int>(
                            value: cityList.any(
                              (c) => c.cityId == _selectedCityId,
                            )
                                ? _selectedCityId
                                : null,
                            isExpanded: true,
                            decoration: _inputDecoration(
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
                                setState(() => _selectedCityId = val),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _FieldLabel(label: 'Pincode', requiredField: true),
                const SizedBox(height: 5),
                TextFormField(
                  controller: _pincodeCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: _inputDecoration('Enter Pincode', primary),
                  validator: (v) => (v == null || v.trim().length < 4)
                      ? 'Valid pincode'
                      : null,
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: primaryFg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: isSubmitting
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
                                'Sign Up',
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
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: GoogleFonts.lato(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: isSubmitting
                          ? null
                          : () {
                              Navigator.pop(context, false);
                              AuthDialogs.showSignIn(
                                context,
                                widget.controller,
                              );
                            },
                      child: Text(
                        'Sign in',
                        style: GoogleFonts.lato(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: primary,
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
    });
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool requiredField;

  const _FieldLabel({required this.label, required this.requiredField});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: '$label ',
        style: GoogleFonts.lato(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
        children: [
          if (requiredField)
            TextSpan(
              text: '*',
              style: GoogleFonts.lato(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.toastErrorIcon,
              ),
            ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint, Color primary) {
  return InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.lato(fontSize: 13, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.toastErrorIcon, width: 1.4),
    ),
  );
}

