import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Step 6 of 6 for Service Vacation: Payment (UI pages 8 and 12).
///
/// - [outstanding] > 0  -> "Payment due" screen (UI page 8). The user
///   pays by card first, then the Submit button turns blue.
/// - [outstanding] == 0 -> "Fully settled" screen (UI page 12).
/// - [outstanding] == null -> placeholders from the UI PDF.
class ServiceVacationPaymentPage extends StatefulWidget {
  const ServiceVacationPaymentPage({
    super.key,
    this.draft,
    this.outstanding,
    this.onSubmitted,
  });

  /// Details from step 1.
  final ServiceVacationDraft? draft;

  /// Outstanding balance in rupees (from step 4).
  final double? outstanding;

  /// Called when the application is submitted (go to the Request submitted page).
  final VoidCallback? onSubmitted;

  @override
  State<ServiceVacationPaymentPage> createState() =>
      _ServiceVacationPaymentPageState();
}

class _ServiceVacationPaymentPageState
    extends State<ServiceVacationPaymentPage> {
  static const _green = Color(0xFF1F7A37);
  static const _greenBg = Color(0xFFE3F3E8);
  static const _amberFg = Color(0xFF8A4B00);
  static const _amberBg = Color(0xFFFFEFD0);

  bool _paying = false;
  bool _paid = false;

  bool get _settled =>
      widget.outstanding != null && widget.outstanding! <= 0;

  bool get _canSubmit => _settled || _paid;

  String get _amountText {
    final a = widget.outstanding;
    if (a == null) return 'Rs. [Outstanding]';
    final parts = a.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
    return 'Rs. $whole.${parts[1]}';
  }

  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    }
  }

  /// MOCK: pretends the card payment worked.
  /// TODO: open the SLT payment gateway and wait for the result.
  Future<void> _payByCard() async {
    if (_paying || _paid) return;
    setState(() => _paying = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _paying = false;
      _paid = true;
    });
  }

  void _submit() {
    if (!_canSubmit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pay your outstanding balance to continue'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final cb = widget.onSubmitted;
    if (cb != null) {
      cb();
      return;
    }
    // Inside the app: open page 9 (Request submitted).
    // TODO: submit the application to the SLT API first.
    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationSubmitted, extra: widget.draft);
      return;
    }
    // Preview mode (no router): just show a message.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Submitted. Next: Request submitted (page 9)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ServiceVacationStepper(currentStep: 6),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 1,
                      minHeight: 4,
                      backgroundColor: Color(0xFFD0D8E2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ServiceVacationColors.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ServiceVacationSectionHeader(
                    title: 'Payment',
                    subtitle: 'Step 6 of 6',
                  ),
                  const SizedBox(height: 16),
                  _card(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Outstanding balance',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 14,
                            color: ServiceVacationColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _settled ? 'Rs. 0.00' : _amountText,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: ServiceVacationColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _chip(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!_settled) ...[
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.credit_card_outlined,
                                size: 24,
                                color: ServiceVacationColors.textPrimary,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Credit / debit card',
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ServiceVacationColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: (_paying || _paid) ? null : _payByCard,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _green,
                                disabledBackgroundColor:
                                    _paid ? _green : const Color(0xFF6FAE82),
                                foregroundColor: Colors.white,
                                disabledForegroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _paid
                                    ? 'Paid'
                                    : _paying
                                        ? 'Processing...'
                                        : 'Pay $_amountText by card',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      _settled
                          ? 'Nothing to pay now. If your account is in credit, it stays on your account. The Rs. 500 admin fee comes on your next bill.'
                          : 'Your account must be fully settled before you can submit. The Rs. 500 admin fee comes on your next bill.',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 14,
                        height: 1.45,
                        color: ServiceVacationColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BlueBottomBar(
        label: 'Submit application',
        hint: _canSubmit ? null : 'Pay your outstanding balance to continue',
        // Blue like the UI. Grey only while the payment is still due (UI page 8).
        enabledLook: _canSubmit,
        onPressed: _submit,
      ),
    );
  }

  Widget _chip() {
    final Color bg;
    final Color fg;
    final String text;
    IconData? icon;
    if (_settled || _paid) {
      bg = _greenBg;
      fg = _green;
      text = _settled ? 'Fully settled' : 'Paid';
      icon = Icons.check_rounded;
    } else {
      bg = _amberBg;
      fg = _amberFg;
      text = 'Payment due';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ServiceVacationColors.outlineTile, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Bottom button bar. Blue like the UI design; [enabledLook] false shows the
/// grey "not ready yet" look from UI page 8 (the button can still be tapped
/// and will explain why it cannot continue).
class _BlueBottomBar extends StatelessWidget {
  const _BlueBottomBar({
    required this.label,
    required this.onPressed,
    this.hint,
    this.enabledLook = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? hint;
  final bool enabledLook;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ServiceVacationColors.surface,
        border: Border(top: BorderSide(color: ServiceVacationColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hint != null) ...[
                Text(
                  hint!,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 14,
                    color: ServiceVacationColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: enabledLook
                        ? ServiceVacationColors.blue
                        : const Color(0xFFC9D0DD),
                    foregroundColor:
                        enabledLook ? Colors.white : const Color(0xFF3E4A5E),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}