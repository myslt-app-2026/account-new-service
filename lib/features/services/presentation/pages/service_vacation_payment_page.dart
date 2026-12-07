import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
  void _navigateBack() {
    if (GoRouter.maybeOf(context)?.canPop() ?? false) {
      context.pop();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.services);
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}