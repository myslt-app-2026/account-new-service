import 'package:flutter/material.dart';

import '../../../../core/constants/app_text_styles.dart';
import '../widgets/service_vacation_widgets.dart';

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
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [],
              ),
            ),
          ),
        ],
      ),
    );
  }
}