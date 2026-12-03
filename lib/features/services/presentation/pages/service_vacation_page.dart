import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/nic_utils.dart';
import '../widgets/request_widgets.dart';
import '../widgets/service_vacation_widgets.dart';
import 'service_vacation_select_services_page.dart';

/// Step 1 of 6 for Service Vacation: collects customer and verification details.
class ServiceVacationPage extends StatefulWidget {
  const ServiceVacationPage({super.key});

  @override
  State<ServiceVacationPage> createState() => _ServiceVacationPageState();
}

class _ServiceVacationPageState extends State<ServiceVacationPage> {
  final _formKey = GlobalKey<FormState>();
  final _detailsKey = GlobalKey();
  final _verifyKey = GlobalKey();
  final _scrollController = ScrollController();
  final _telephoneController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _nicController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();

  bool _showErrors = false;
  bool _isMobileValid = false;
  bool _hasEmailText = false;

  @override
  void initState() {
    super.initState();
    _mobileController.addListener(_onMobileChanged);
    _emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    _mobileController.removeListener(_onMobileChanged);
    _emailController.removeListener(_onEmailChanged);
    _scrollController.dispose();
    _telephoneController.dispose();
    _customerNameController.dispose();
    _addressController.dispose();
    _nicController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onMobileChanged() {
    final valid = _validateMobile(_mobileController.text) == null;
    if (valid != _isMobileValid) {
      setState(() => _isMobileValid = valid);
    }
  }

  void _onEmailChanged() {
    final hasText = _emailController.text.isNotEmpty;
    if (hasText != _hasEmailText) {
      setState(() => _hasEmailText = hasText);
    }
  }

  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.serviceVacation);
    }
  }

  String? _validateTelephone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (digits.isEmpty) return 'Enter telephone number';
    if (!RegExp(r'^(?:\+94|0)\d{9}$').hasMatch(digits)) {
      return 'Enter a valid 10-digit SLT telephone number';
    }
    return null;
  }

  String? _validateMobile(String? value) {
    final normalized = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    return mobileValidator(normalized);
  }

  String? _validateNicOrBr(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter NIC or Business Registration number';
    if (NicUtils.parse(text) != null) return null;
    if (RegExp(r'^[A-Za-z0-9/\-]{5,20}$').hasMatch(text)) return null;
    return 'Enter a valid NIC or Business Registration number';
  }

  String? _validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter customer email address';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  void _handleContinue() {
    FocusScope.of(context).unfocus();
    setState(() => _showErrors = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      final detailsInvalid = _validateTelephone(_telephoneController.text) != null ||
          requiredText(_customerNameController.text) != null ||
          requiredText(_addressController.text, min: 4) != null ||
          _validateNicOrBr(_nicController.text) != null;

      final targetContext =
          (detailsInvalid ? _detailsKey : _verifyKey).currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields to continue.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final draft = ServiceVacationDraft(
      telephone: _telephoneController.text.trim(),
      customerName: _customerNameController.text.trim(),
      address: _addressController.text.trim(),
      nicOrBr: _nicController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim(),
    );

    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationServices, extra: draft);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceVacationSelectServicesPage(draft: draft),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ServiceVacationColors.pageBg,
      body: Column(
        children: [
          ServiceVacationTopBar(
            title: 'Service Vacation',
            onBack: _navigateBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Form(
                key: _formKey,
                autovalidateMode: _showErrors
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ServiceVacationStepper(currentStep: 1),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 1 / 6,
                        minHeight: 4,
                        backgroundColor: Color(0xFFD0D8E2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          ServiceVacationColors.skyBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const ServiceVacationSectionHeader(
                      title: 'Your details',
                      subtitle: 'Step 1 of 6',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBannerCard(),
                    const SizedBox(height: 12),
                    _DetailsCard(
                      key: _detailsKey,
                      telephoneController: _telephoneController,
                      customerNameController: _customerNameController,
                      addressController: _addressController,
                      nicController: _nicController,
                      validateTelephone: _validateTelephone,
                      validateName: (v) => requiredText(v),
                      validateAddress: (v) => requiredText(v, min: 4),
                      validateNicOrBr: _validateNicOrBr,
                    ),
                    const SizedBox(height: 22),
                    const ServiceVacationSectionHeader(title: "Verify it's you"),
                    const SizedBox(height: 8),
                    Text(
                      'Please enter the mobile number registered with SLT for this connection. For your security, the OTP will be sent only if this number matches SLT records.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 13,
                        color: ServiceVacationColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _MobileVerifyCard(
                      key: _verifyKey,
                      controller: _mobileController,
                      validator: _validateMobile,
                      isMobileValid: _isMobileValid,
                    ),
                    const SizedBox(height: 12),
                    _EmailInputCard(
                      controller: _emailController,
                      validator: _validateEmail,
                      hasText: _hasEmailText,
                      onClear: () => _emailController.clear(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ServiceVacationBottomButton(
        label: 'Continue',
        onPressed: _handleContinue,
      ),
    );
  }
}

class _InfoBannerCard extends StatelessWidget {
  const _InfoBannerCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ServiceVacationColors.softBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ServiceVacationColors.outlinePrimary,
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline_rounded,
              color: ServiceVacationColors.blue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Details for SLT connection records',
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ServiceVacationColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Enter the details registered with SLT for this connection.',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: ServiceVacationColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    super.key,
    required this.telephoneController,
    required this.customerNameController,
    required this.addressController,
    required this.nicController,
    required this.validateTelephone,
    required this.validateName,
    required this.validateAddress,
    required this.validateNicOrBr,
  });

  final TextEditingController telephoneController;
  final TextEditingController customerNameController;
  final TextEditingController addressController;
  final TextEditingController nicController;
  final String? Function(String?) validateTelephone;
  final String? Function(String?) validateName;
  final String? Function(String?) validateAddress;
  final String? Function(String?) validateNicOrBr;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          _DetailInputRow(
            icon: Icons.call_outlined,
            label: 'Telephone number',
            hint: 'Enter SLT telephone number',
            controller: telephoneController,
            keyboardType: TextInputType.phone,
            validator: validateTelephone,
          ),
          const Divider(height: 1, color: ServiceVacationColors.divider),
          _DetailInputRow(
            icon: Icons.person_outline_rounded,
            label: 'Customer name / Company name',
            hint: 'Enter customer or company name',
            controller: customerNameController,
            textCapitalization: TextCapitalization.words,
            validator: validateName,
          ),
          const Divider(height: 1, color: ServiceVacationColors.divider),
          _DetailInputRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            hint: 'Enter connection address',
            controller: addressController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            validator: validateAddress,
          ),
          const Divider(height: 1, color: ServiceVacationColors.divider),
          _DetailInputRow(
            icon: Icons.badge_outlined,
            label: 'NIC / Business Registration number',
            hint: 'Enter NIC or Business Reg. no.',
            controller: nicController,
            textCapitalization: TextCapitalization.characters,
            validator: validateNicOrBr,
          ),
        ],
      ),
    );
  }
}

class _DetailInputRow extends StatelessWidget {
  const _DetailInputRow({
    required this.icon,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
  });

  final IconData icon;
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _FieldIconBadge(icon: icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: ServiceVacationColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  textCapitalization: textCapitalization,
                  minLines: 1,
                  maxLines: maxLines,
                  validator: validator,
                  cursorColor: ServiceVacationColors.blue,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ServiceVacationColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      color: ServiceVacationColors.textHint,
                      fontWeight: FontWeight.w400,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: InputBorder.none,
                    errorStyle: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileVerifyCard extends StatelessWidget {
  const _MobileVerifyCard({
    super.key,
    required this.controller,
    required this.validator,
    required this.isMobileValid,
  });

  final TextEditingController controller;
  final String? Function(String?) validator;
  final bool isMobileValid;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: _FieldIconBadge(icon: Icons.smartphone_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Registered mobile number',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        color: ServiceVacationColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    TextFormField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      validator: validator,
                      cursorColor: ServiceVacationColors.blue,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ServiceVacationColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter registered mobile number',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 14,
                          color: ServiceVacationColors.textHint,
                          fontWeight: FontWeight.w400,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        border: InputBorder.none,
                        errorStyle: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isMobileValid) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: ServiceVacationColors.activeBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: ServiceVacationColors.activeFg.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: ServiceVacationColors.activeFg,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mobile number format verified for OTP.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ServiceVacationColors.activeFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmailInputCard extends StatelessWidget {
  const _EmailInputCard({
    required this.controller,
    required this.validator,
    required this.hasText,
    required this.onClear,
  });

  final TextEditingController controller;
  final String? Function(String?) validator;
  final bool hasText;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: _FieldIconBadge(icon: Icons.mail_outline_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer email address',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: ServiceVacationColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.emailAddress,
                  validator: validator,
                  cursorColor: ServiceVacationColors.blue,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: ServiceVacationColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter customer email address',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      color: ServiceVacationColors.textHint,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    suffixIcon: hasText
                        ? IconButton(
                            onPressed: onClear,
                            tooltip: 'Clear email',
                            icon: const Icon(
                              Icons.cancel_rounded,
                              size: 20,
                              color: ServiceVacationColors.textHint,
                            ),
                          )
                        : null,
                    border: _emailBorder(ServiceVacationColors.outlinePrimary),
                    enabledBorder:
                        _emailBorder(ServiceVacationColors.outlinePrimary),
                    focusedBorder: _emailBorder(
                      ServiceVacationColors.blue,
                      width: 1.8,
                    ),
                    errorBorder: _emailBorder(AppColors.error),
                    focusedErrorBorder:
                        _emailBorder(AppColors.error, width: 1.6),
                    errorStyle: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _emailBorder(Color color, {double width = 1.4}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ServiceVacationColors.outlineTile,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _FieldIconBadge extends StatelessWidget {
  const _FieldIconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ServiceVacationColors.outlineTile,
          width: 1.3,
        ),
      ),
      child: Icon(icon, color: ServiceVacationColors.blue, size: 19),
    );
  }
}
