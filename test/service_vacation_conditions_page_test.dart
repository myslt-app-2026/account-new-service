import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:account_new_service/core/router/app_router.dart';
import 'package:account_new_service/features/services/presentation/pages/service_vacation_conditions_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('displays Service Vacation conditions and Terms sheet',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ServiceVacationConditionsPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Service Vacation'), findsOneWidget);
    expect(find.text('Before you apply'), findsOneWidget);
    expect(find.text('Only the registered owner can apply.'), findsOneWidget);
    expect(
      find.text('Services can be paused for up to 4 months, once a year.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Any outstanding bill must be settled before the vacation starts.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Line rental is still charged for Megaline and SLT Fibre.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'A one-time Rs. 500 admin fee + government taxes will be added to your next bill with the voice rental.',
      ),
      findsOneWidget,
    );
    expect(find.text('Terms & Conditions'), findsOneWidget);
    expect(find.text('Start Application'), findsOneWidget);

    await tester.ensureVisible(find.text('Terms & Conditions'));
    await tester.tap(find.text('Terms & Conditions'));
    await tester.pumpAndSettle();

    expect(
      find.text('Service Vacation Terms & Conditions'),
      findsOneWidget,
    );
    await tester.tap(find.text('I Understand'));
    await tester.pumpAndSettle();
    expect(find.text('Service Vacation Terms & Conditions'), findsNothing);
  });

  testWidgets('navigates from conditions page to application flow',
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

    expect(find.text('Before you apply'), findsOneWidget);

    await tester.tap(find.text('Start Application'));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Select the service'), findsOneWidget);
  });
}
