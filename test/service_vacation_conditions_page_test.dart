import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:account_new_service/core/router/app_router.dart';
import 'package:account_new_service/features/services/presentation/pages/service_vacation_conditions_page.dart';
import 'package:account_new_service/features/services/presentation/pages/service_vacation_select_services_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('displays Service Vacation Terms & Conditions list',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ServiceVacationConditionsPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service Vacation'), findsWidgets);
    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Terms & Conditions'), findsOneWidget);
    expect(
      find.text(
        'Only the registered owner can apply. Verification is done with an OTP sent to the SLT-registered mobile number.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Services can be paused for up to 4 months, once a year, and resume automatically on the selected date.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Any outstanding bill must be settled before the vacation starts.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Line rental is still charged for Megaline and SLT Fibre. Broadband and PEO TV rentals are waived.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'A one-time Rs. 500 admin fee + government taxes will be added to the next bill with the voice rental. This fee is not refunded once the vacation starts.',
      ),
      findsOneWidget,
    );
    expect(find.text('Start Application'), findsOneWidget);
  });

  testWidgets('navigates Conditions -> Your details (Step 1) -> Services to pause (Step 2)',
      (tester) async {
    appRouter.go(AppRoutes.serviceVacation);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: appRouter,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Application'));
    await tester.pumpAndSettle();

    expect(find.text('Your details'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(
      find.text('Please complete all required fields to continue.'),
      findsOneWidget,
    );

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(6));

    await tester.enterText(fields.at(0), '0112000000');
    await tester.enterText(fields.at(1), 'Test Customer');
    await tester.enterText(fields.at(2), 'Sample Street, Colombo');
    await tester.enterText(fields.at(3), '199500100001');
    await tester.enterText(fields.at(4), '0770000000');
    await tester.enterText(fields.at(5), 'customer@example.com');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Services to pause'), findsOneWidget);
    expect(find.text('Step 2 of 6'), findsOneWidget);

    await tester.tap(find.text('Broadband'));
    await tester.tap(find.text('PEO TV'));
    await tester.pumpAndSettle();

    expect(find.text('Continue · 2 selected'), findsOneWidget);
    await tester.tap(find.text('Continue · 2 selected'));
    await tester.pumpAndSettle();

    expect(find.text('Vacation period'), findsOneWidget);
    expect(find.text('Step 3 of 6'), findsOneWidget);
    expect(find.text('Deactivation date'), findsOneWidget);
    expect(find.text('Resume date'), findsOneWidget);
    expect(find.text('Select date'), findsNWidgets(2));
    expect(find.text('0 days selected'), findsOneWidget);
    expect(find.text('Max 4 months'), findsOneWidget);

    final today = DateTime.now();
    await tester.tap(find.text('Deactivation date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${today.day}').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resume date'));
    await tester.pumpAndSettle();
    if (today.day <= 20) {
      await tester.tap(find.text('${today.day + 5}').first);
    } else {
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5').first);
    }
    await tester.pumpAndSettle();

    expect(find.text('Select date'), findsNothing);
    expect(find.text('0 days selected'), findsNothing);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Balance & charges'), findsOneWidget);
    expect(find.text('Step 4 of 6'), findsOneWidget);
    expect(find.text('PAY NOW'), findsOneWidget);
    expect(find.text('ON YOUR NEXT BILL'), findsOneWidget);
    expect(find.text('Monthly rental during vacation'), findsOneWidget);
    expect(find.text('Continue to declaration'), findsOneWidget);

    await tester.tap(find.text('Continue to declaration'));
    await tester.pumpAndSettle();

    expect(find.text('Review & declaration'), findsOneWidget);
    expect(find.text('Step 5 of 6'), findsOneWidget);
  });

  testWidgets('allows selecting services to pause in Step 2 of 6',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ServiceVacationSelectServicesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services to pause'), findsOneWidget);
    expect(find.text('Step 2 of 6'), findsOneWidget);
    expect(find.text('Voice'), findsOneWidget);
    expect(find.text('Broadband'), findsOneWidget);
    expect(find.text('PEO TV'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Broadband'));
    await tester.tap(find.text('PEO TV'));
    await tester.pumpAndSettle();

    expect(find.text('Continue · 2 selected'), findsOneWidget);
  });
}
