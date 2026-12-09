import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';

/// Final screen for Service Vacation: Request submitted (UI page 9).
class ServiceVacationSubmittedPage extends StatelessWidget {
  const ServiceVacationSubmittedPage({
    super.key,
    this.crNo,
    this.accountNo,
    this.services = const ['Broadband', 'PEO TV'],
    this.deactivationDate,
    this.resumeDate,
  });

  /// Reference number returned by the SLT API after submitting.
  /// TODO: pass the real CR number and account number.
  final String? crNo;
  final String? accountNo;

  /// Services chosen in step 2, and the dates chosen in step 3.
  final List<String> services;
  final DateTime? deactivationDate;
  final DateTime? resumeDate;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _green = Color(0xFF1F7A37);
  static const _greenBg = Color(0xFFE3F3E8);

  String _fmt(DateTime? d, String placeholder) => d == null
      ? placeholder
      : '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

  void _backToHome(BuildContext context) {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  void _download(BuildContext context) {
    // TODO: download the acknowledgement PDF from the SLT API.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Acknowledgement PDF will be available soon'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final start = _fmt(deactivationDate, '[Start date]');
    final end = _fmt(resumeDate, '[End date]');
    final serviceNames = services.join(' and ');

    return Scaffold(
      backgroundColor: ServiceVacationColors.pageBg,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: ServiceVacationColors.surface,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 28,
              16,
              20,
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: _greenBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, size: 44, color: _green),
                ),
                const SizedBox(height: 16),
                Text(
                  'Request submitted',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: ServiceVacationColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 14,
                      color: ServiceVacationColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Reference '),
                      TextSpan(
                        text: crNo ?? '[CR No.]',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ServiceVacationColors.textPrimary,
                        ),
                      ),
                      TextSpan(text: ' · Account ${accountNo ?? '[Acct. No.]'}'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: ServiceVacationColors.divider),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What happens next',
                          style: _heading,
                        ),
                        const SizedBox(height: 14),
                        _step(
                          dot: _Dot.done,
                          title: 'Verified and signed',
                          subtitle: 'OTP confirmed on your SLT-registered mobile',
                        ),
                        _step(
                          dot: _Dot.done,
                          title: 'Outstanding balance paid',
                          subtitle: 'Account fully paid',
                        ),
                        _step(
                          dot: _Dot.current,
                          title: 'Approval by Regional Manager',
                          subtitle: 'You will get an SMS when approved',
                        ),
                        _step(
                          dot: _Dot.pending,
                          title: 'Services paused',
                          subtitle: '$serviceNames on $start',
                        ),
                        _step(
                          dot: _Dot.pending,
                          title: 'Services resume',
                          subtitle: 'Automatically on $end',
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Need to cancel or resume early?', style: _heading),
                        const SizedBox(height: 8),
                        Text(
                          'Contact your SLT Regional Office with your reference number, to cancel before $start or to resume before $end.',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 14,
                            height: 1.45,
                            color: ServiceVacationColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () => _download(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ServiceVacationColors.textPrimary,
                        side: const BorderSide(
                          color: ServiceVacationColors.outlineTile,
                          width: 1.3,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Download acknowledgement (PDF)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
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
        label: 'Back to home',
        onPressed: () => _backToHome(context),
      ),
    );
  }

  TextStyle get _heading => AppTextStyles.titleMedium.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: ServiceVacationColors.textPrimary,
      );

  Widget _step({
    required _Dot dot,
    required String title,
    required String subtitle,
    bool last = false,
  }) {
    final Widget circle;
    switch (dot) {
      case _Dot.done:
        circle = Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
        );
      case _Dot.current:
        circle = Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: ServiceVacationColors.blue, width: 2.6),
          ),
        );
      case _Dot.pending:
        circle = Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD0D8E2), width: 2),
          ),
        );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                circle,
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: const Color(0xFFD0D8E2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ServiceVacationColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 13.5,
                      height: 1.35,
                      color: ServiceVacationColors.textSecondary,
                    ),
                  ),
                ],
              ),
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

enum _Dot { done, current, pending }

/// Bottom button bar that is always blue, like the UI design.
class _BlueBottomBar extends StatelessWidget {
  const _BlueBottomBar({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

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
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: ServiceVacationColors.blue,
                foregroundColor: Colors.white,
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
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}