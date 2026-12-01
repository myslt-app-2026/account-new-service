import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/nic_utils.dart';
import '../widgets/request_widgets.dart';

/// Step 1 of 6 for Service Vacation: collects customer and verification details.
class ServiceVacationPage extends StatefulWidget {
  const ServiceVacationPage({super.key});

  @override
  State<ServiceVacationPage> createState() => _ServiceVacationPageState();
}

class _ServiceVacationPageState extends State<ServiceVacationPage> {
  final _formKey = GlobalKey<FormState>();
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
    _telephoneController.dispose();
    _customerNameController.dispose();
    _addressController.dispose();
    _nicController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onMobileChanged() {
    final valid = mobileValidator(_mobileController.text) == null;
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
      return 'Enter a valid SLT telephone number';
    }
    return null;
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
    setState(() => _showErrors = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 26,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Details Captured',
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Step 1 of 6 details are ready to proceed.',
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _SummaryLine('Telephone', _telephoneController.text.trim()),
            _SummaryLine('Name', _customerNameController.text.trim()),
            _SummaryLine('Address', _addressController.text.trim()),
            _SummaryLine('NIC / BR', _nicController.text.trim()),
            _SummaryLine('Mobile', _mobileController.text.trim()),
            _SummaryLine('Email', _emailController.text.trim()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Edit'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.services);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textOnPrimary,
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FD),
      body: Column(
        children: [
          _TopBrandWaveBar(
            onNotificationTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications for your SLT account.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            onProfileTap: _navigateBack,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Form(
                key: _formKey,
                autovalidateMode: _showErrors
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SubHeaderRow(
                      title: 'Service Vacation',
                      onBack: _navigateBack,
                    ),
                    const SizedBox(height: 14),
                    const _SixStepIndicator(currentStep: 1),
                    const SizedBox(height: 20),
                    const _SectionTitleBar(
                      title: 'Your details',
                      subtitle: 'Step 1 of 6',
                    ),
                    const SizedBox(height: 12),
                    const _InfoBannerCard(),
                    const SizedBox(height: 12),
                    _DetailsCard(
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
                    const _SectionTitleBar(title: "Verify it's you"),
                    const SizedBox(height: 8),
                    Text(
                      'Please enter the mobile number registered with SLT for this connection. For your security, the OTP will be sent only if this number matches SLT records.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _MobileVerifyCard(
                      controller: _mobileController,
                      validator: mobileValidator,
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
      bottomNavigationBar: _ContinueBar(onContinue: _handleContinue),
    );
  }
}

class _TopBrandWaveBar extends StatelessWidget {
  const _TopBrandWaveBar({
    required this.onNotificationTap,
    required this.onProfileTap,
  });

  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: topInset + 72,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: const _HeaderWaveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0370D7),
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, topInset + 10, 16, 16),
            child: Row(
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CustomPaint(painter: _WhiteBrandStripesPainter()),
                ),
                const SizedBox(width: 8),
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.titleLarge.copyWith(
                      fontSize: 20,
                      letterSpacing: -0.3,
                      color: AppColors.textOnPrimary,
                    ),
                    children: const [
                      TextSpan(
                        text: 'My',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextSpan(
                        text: 'SLT',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onNotificationTap,
                  tooltip: 'Notifications',
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.textOnPrimary,
                        size: 24,
                      ),
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryDark,
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onProfileTap,
                  tooltip: 'Profile',
                  icon: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.textOnPrimary,
                    size: 24,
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

class _HeaderWaveClipper extends CustomClipper<Path> {
  const _HeaderWaveClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 14)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height - 26,
        size.width * 0.55,
        size.height - 12,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height + 2,
        size.width,
        size.height - 10,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _WhiteBrandStripesPainter extends CustomPainter {
  const _WhiteBrandStripesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final cyanPaint = Paint()
      ..color = AppColors.tealLight
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.45, 3),
      Offset(4, size.height * 0.62),
      whitePaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.78, 5),
      Offset(6, size.height * 0.92),
      cyanPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SubHeaderRow extends StatelessWidget {
  const _SubHeaderRow({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: const Color(0xFFDCE6F2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Text(
          title,
          style: AppTextStyles.headlineSmall.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _SixStepIndicator extends StatelessWidget {
  const _SixStepIndicator({required this.currentStep});

  final int currentStep;
  static const int _totalSteps = 6;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          for (var step = 1; step <= _totalSteps; step++) ...[
            _StepCircle(
              number: step,
              isActive: step == currentStep,
              isDone: step < currentStep,
            ),
            if (step < _totalSteps)
              Expanded(
                child: Container(
                  height: 1.5,
                  color: step < currentStep
                      ? AppColors.primary
                      : const Color(0xFFD5DFEC),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.number,
    required this.isActive,
    required this.isDone,
  });

  final int number;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final highlighted = isActive || isDone;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlighted ? AppColors.primary : AppColors.surfaceLight,
        border: Border.all(
          color: highlighted ? AppColors.primary : const Color(0xFFCBD5E1),
          width: 1.4,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: isDone
          ? const Icon(Icons.check, size: 15, color: AppColors.textOnPrimary)
          : Text(
              '$number',
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                color: highlighted
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
            ),
    );
  }
}

class _SectionTitleBar extends StatelessWidget {
  const _SectionTitleBar({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: subtitle != null ? 38 : 22,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTextStyles.headlineMedium.copyWith(
                fontSize: subtitle != null ? 20 : 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ],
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
        color: AppColors.navActiveBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD5E5FA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline_rounded,
              color: AppColors.primary,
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
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Enter the details registered with SLT for this connection.',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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
          const Divider(height: 1, color: AppColors.dividerLight),
          _DetailInputRow(
            icon: Icons.person_outline_rounded,
            label: 'Customer name / Company name',
            hint: 'Enter customer or company name',
            controller: customerNameController,
            textCapitalization: TextCapitalization.words,
            validator: validateName,
          ),
          const Divider(height: 1, color: AppColors.dividerLight),
          _DetailInputRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            hint: 'Enter connection address',
            controller: addressController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            validator: validateAddress,
          ),
          const Divider(height: 1, color: AppColors.dividerLight),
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
                    color: AppColors.textSecondary,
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
                  cursorColor: AppColors.primary,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      color: AppColors.textTertiary,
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
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    TextFormField(
                      controller: controller,
                      keyboardType: TextInputType.phone,
                      validator: validator,
                      cursorColor: AppColors.primary,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter registered mobile number',
                        hintStyle: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 14,
                          color: AppColors.textTertiary,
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
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mobile number format verified for OTP.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.successText,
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
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.emailAddress,
                  validator: validator,
                  cursorColor: AppColors.primary,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter customer email address',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      color: AppColors.textTertiary,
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
                              color: AppColors.textTertiary,
                            ),
                          )
                        : null,
                    border: _emailBorder(const Color(0xFFB6C6DC)),
                    enabledBorder: _emailBorder(const Color(0xFFB6C6DC)),
                    focusedBorder: _emailBorder(AppColors.primary, width: 1.6),
                    errorBorder: _emailBorder(AppColors.error),
                    focusedErrorBorder: _emailBorder(AppColors.error, width: 1.6),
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

  OutlineInputBorder _emailBorder(Color color, {double width = 1.2}) {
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
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE6F2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
        color: AppColors.navActiveBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0ECFA)),
      ),
      child: Icon(icon, color: AppColors.textHeading, size: 19),
    );
  }
}

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            child: Ink(
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: AppColors.headerGradient,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: InkWell(
                onTap: onContinue,
                borderRadius: BorderRadius.circular(28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Continue',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.textOnPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.textOnPrimary,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
