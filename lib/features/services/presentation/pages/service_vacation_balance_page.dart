import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/app_router.dart';
import '../widgets/service_vacation_widgets.dart';
import 'service_vacation_review_page.dart';

/// Step 4 of 6 for Service Vacation: shows outstanding balance and rental charges.
class ServiceVacationBalancePage extends StatelessWidget {
  const ServiceVacationBalancePage({
    super.key,
    this.draft,
    this.selectedServices = const [],
    this.deactivationDate,
    this.resumeDate,
    this.outstandingBalance,
  });

  final ServiceVacationDraft? draft;
  final List<String> selectedServices;
  final DateTime? deactivationDate;
  final DateTime? resumeDate;
  final double? outstandingBalance;

  void _handleContinue(BuildContext context) {
    final flowData = ServiceVacationFlowData(
      draft: draft,
      selectedServices: selectedServices,
      deactivationDate: deactivationDate,
      resumeDate: resumeDate,
      outstandingBalance: outstandingBalance,
    );

    if (GoRouter.maybeOf(context) != null) {
      context.push(AppRoutes.serviceVacationReview, extra: flowData);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServiceVacationReviewPage(
            draft: draft,
            services: selectedServices.isEmpty
                ? const ['Broadband', 'PEO TV']
                : selectedServices,
            deactivationDate: deactivationDate,
            resumeDate: resumeDate,
            outstanding: outstandingBalance == null
                ? null
                : 'Rs. ${outstandingBalance!.toStringAsFixed(2)}',
          ),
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
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ServiceVacationStepper(currentStep: 4),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 4 / 6,
                      minHeight: 4,
                      backgroundColor: ServiceVacationColors.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ServiceVacationColors.skyBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ServiceVacationSectionHeader(
                    title: 'Balance & charges',
                    subtitle: 'Step 4 of 6',
                  ),
                  const SizedBox(height: 20),
                  _buildOutstandingCard(),
                  const SizedBox(height: 14),
                  _buildAdminFeeCard(),
                  const SizedBox(height: 14),
                  _buildMonthlyRentalCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ServiceVacationBottomButton(
        label: 'Continue to declaration',
        onPressed: () => _handleContinue(context),
        showArrow: true,
      ),
    );
  }

  Widget _buildOutstandingCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            icon: Icons.account_balance_wallet_outlined,
            title: 'PAY NOW',
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Outstanding balance',
                      style: _titleStyle(),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Up to today, from your SLT bill',
                      style: _bodyStyle(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                outstandingBalance == null
                    ? 'Rs. [Amount]'
                    : 'Rs. ${outstandingBalance!.toStringAsFixed(2)}',
                style: _amountStyle(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(
            color: ServiceVacationColors.divider,
            height: 1,
          ),
          const SizedBox(height: 12),
          Text(
            'Your account must be fully settled before '
            'the vacation can start.',
            style: _bodyStyle(),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminFeeCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            icon: Icons.receipt_long_outlined,
            title: 'ON YOUR NEXT BILL',
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'One-time admin fee',
                      style: _titleStyle(),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Added once with your voice rental',
                      style: _bodyStyle(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rs. 500',
                    style: _amountStyle(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '+ govt. taxes',
                    style: _bodyStyle(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(
            color: ServiceVacationColors.divider,
            height: 1,
          ),
          const SizedBox(height: 12),
          Text(
            'Taxes are calculated on your bill at the '
            'rates that apply then. Nothing to pay '
            'for this today.',
            style: _bodyStyle(),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyRentalCard() {
    final broadbandPaused = selectedServices.any(
      (service) => service.toLowerCase().contains('broadband'),
    );

    final peoTvPaused = selectedServices.any(
      (service) => service.toLowerCase().contains('peo'),
    );

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            icon: Icons.calendar_today_outlined,
            title: 'Monthly rental during vacation',
          ),
          const SizedBox(height: 8),
          _buildRentalRow(
            title: 'Telephone line rental',
            isWaived: false,
          ),
          const Divider(
            color: ServiceVacationColors.divider,
            height: 1,
          ),
          _buildRentalRow(
            title: 'Broadband rental',
            isWaived: broadbandPaused,
          ),
          const Divider(
            color: ServiceVacationColors.divider,
            height: 1,
          ),
          _buildRentalRow(
            title: 'PEO TV rental',
            isWaived: peoTvPaused,
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ServiceVacationColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ServiceVacationColors.outlineMuted,
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildCardHeader({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: ServiceVacationColors.softBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 23,
            color: ServiceVacationColors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.titleSmall.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ServiceVacationColors.blue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRentalRow({
    required String title,
    required bool isWaived,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: ServiceVacationColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildStatusBadge(isWaived: isWaived),
        ],
      ),
    );
  }

  Widget _buildStatusBadge({required bool isWaived}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: isWaived ? const Color(0xFFE1F5E4) : const Color(0xFFFFF2D6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isWaived ? 'Waived' : 'Charged',
        style: AppTextStyles.bodySmall.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: isWaived ? const Color(0xFF278A38) : const Color(0xFF996000),
        ),
      ),
    );
  }

  TextStyle _titleStyle() {
    return AppTextStyles.titleSmall.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: ServiceVacationColors.textPrimary,
    );
  }

  TextStyle _bodyStyle() {
    return AppTextStyles.bodySmall.copyWith(
      fontSize: 12.5,
      height: 1.5,
      color: ServiceVacationColors.textSecondary,
    );
  }

  TextStyle _amountStyle() {
    return AppTextStyles.titleMedium.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: ServiceVacationColors.textPrimary,
    );
  }
}
