import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Step 6 of 6 for Service Vacation: Payment (UI page 8, and page 12 when
/// the balance is already Rs. 0.00).
class ServiceVacationPaymentPage extends StatefulWidget {
  const ServiceVacationPaymentPage({
    super.key,
    this.draft,
    this.outstanding = 1250.0,
    this.onSubmitted,
  });

  /// Details from step 1.
  final ServiceVacationDraft? draft;

  /// Outstanding balance from step 4. 0 means nothing to pay.
  /// TODO: get the real amount from the SLT bill API.
  final double outstanding;

  /// Called after the application is submitted (go to the Request submitted page).
  final VoidCallback? onSubmitted;

  @override
  State<ServiceVacationPaymentPage> createState() =>
      _ServiceVacationPaymentPageState();
}

class _ServiceVacationPaymentPageState
    extends State<ServiceVacationPaymentPage> {
  static const _payGreen = Color(0xFF1F7A37);
  static const _paidBg = Color(0xFFE3F3E8);
  static const _dueBg = Color(0xFFFFEFD2);
  static const _dueFg = Color(0xFF8A4B08);

  late bool _paid = widget.outstanding <= 0;
  bool _paying = false;
  bool _submitting = false;

  String _money(double v) {
    final parts = v.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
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

  /// MOCK: payment always succeeds.
  /// TODO: open the card payment gateway and wait for the result.
  Future<void> _pay() async {
    if (_paying) return;
    setState(() => _paying = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _paying = false;
      _paid = true;
    });
  }

  /// MOCK: submit always succeeds.
  /// TODO: send the Service Vacation request to the SLT API.
  Future<void> _submit() async {
    if (!_paid || _submitting) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _submitting = false);

    final cb = widget.onSubmitted;
    if (cb != null) {
      cb();
      return;
    }
    // TODO: open page 9 (Request submitted) once it exists.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Submitted. Next: Request submitted (page 9)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = _money(widget.outstanding);
    final nothingToPay = widget.outstanding <= 0;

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
                        Text(
                          _paid && !nothingToPay ? 'Rs. 0.00' : amount,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: ServiceVacationColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _statusChip(),
                      ],
                    ),
                  ),
                  if (!_paid) ...[
                    const SizedBox(height: 14),
                    _card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.credit_card_outlined,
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
                              onPressed: _paying ? null : _pay,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _payGreen,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: _payGreen,
                                disabledForegroundColor: Colors.white70,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _paying
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Pay $amount by card',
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
                  ],
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      nothingToPay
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
      bottomNavigationBar: Container(
        color: ServiceVacationColors.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_paid)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'Pay your outstanding balance to continue',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 13.5,
                    color: ServiceVacationColors.textSecondary,
                  ),
                ),
              ),
            ServiceVacationBottomButton(
              label: _submitting ? 'Submitting...' : 'Submit application',
              onPressed: (_paid && !_submitting) ? _submit : null,
              showArrow: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip() {
    final ok = _paid;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: ok ? _paidBg : _dueBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ok) ...[
            const Icon(Icons.check_rounded, size: 18, color: _payGreen),
            const SizedBox(width: 6),
          ],
          Text(
            ok ? 'Fully settled' : 'Payment due',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ok ? _payGreen : _dueFg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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