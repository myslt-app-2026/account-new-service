// Local preview only (do NOT commit this file).
// Run:  flutter run -d emulator-5554 -t lib/preview_vacation_review.dart
import 'package:flutter/material.dart';

import 'features/services/presentation/pages/service_vacation_review_page.dart';
import 'features/services/presentation/widgets/service_vacation_widgets.dart';

void main() => runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ServiceVacationReviewPage(
          draft: const ServiceVacationDraft(
            telephone: '0912260127',
            customerName: 'Mr. Demo Customer',
            address: 'Demo address, Colombo',
            nicOrBr: '199754001234',
            mobile: '0771234567',
            email: 'demo@example.com',
          ),
          services: const ['Broadband', 'PEO TV'],
          deactivationDate: DateTime(2026, 12, 7),
          resumeDate: DateTime(2027, 3, 6),
          outstanding: 'Rs. 1,250.00',
        ),
      ),
    );