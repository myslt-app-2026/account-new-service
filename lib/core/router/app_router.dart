import 'package:go_router/go_router.dart';
import '../../features/services/presentation/pages/services_page.dart';
import '../../features/services/presentation/pages/reconnection_step1_page.dart';
import '../../features/services/presentation/pages/relocation_page.dart';
import '../../features/services/presentation/pages/service_vacation_balance_page.dart';
import '../../features/services/presentation/pages/service_vacation_conditions_page.dart';
import '../../features/services/presentation/pages/service_vacation_page.dart';
import '../../features/services/presentation/pages/service_vacation_period_page.dart';
import '../../features/services/presentation/pages/service_vacation_select_services_page.dart';
import '../../features/services/presentation/pages/service_vacation_review_page.dart';
import '../../features/services/presentation/pages/service_vacation_sign_page.dart';
import '../../features/services/presentation/widgets/service_vacation_widgets.dart';
import '../../features/services/presentation/pages/transfer_ownership_page.dart';
import '../../features/services/presentation/pages/additional_request_page.dart';
import '../../features/packages/presentation/pages/package_upgrade_page.dart';
import '../../features/services/presentation/pages/service_vacation_payment_page.dart';
import '../../features/services/presentation/pages/service_vacation_submitted_page.dart';
import '../../features/services/presentation/pages/service_vacation_mobile_mismatch_page.dart';

abstract final class AppRoutes {
 static const services = '/services', home = services, reconnection = '/services/reconnection', relocation = '/services/relocation', serviceVacation = '/services/vacation', serviceVacationApply = '/services/vacation/apply', serviceVacationServices = '/services/vacation/services', serviceVacationPeriod = '/services/vacation/period', serviceVacationBalance = '/services/vacation/balance', serviceVacationReview = '/services/vacation/review', serviceVacationSign = '/services/vacation/sign', serviceVacationPayment = '/services/vacation/payment', serviceVacationSubmitted = '/services/vacation/submitted', serviceVacationMobileMismatch = '/services/vacation/mobile-mismatch', transferOwnership = '/services/transfer-ownership', packageUpgrade = '/packages/upgrade', termination = '/services/termination', refund = '/services/refund', general = '/services/general';
}
final appRouter = GoRouter(initialLocation: AppRoutes.services, routes: [
 GoRoute(path: AppRoutes.services, builder: (_, __) => const ServicesPage()),
 GoRoute(path: AppRoutes.reconnection, builder: (_, __) => const ReconnectionStep1Page()),
 GoRoute(path: AppRoutes.relocation, builder: (_, __) => const RelocationPage()),
 GoRoute(path: AppRoutes.serviceVacation, builder: (_, __) => const ServiceVacationConditionsPage()),
 GoRoute(path: AppRoutes.serviceVacationApply, builder: (_, __) => const ServiceVacationPage()),
 GoRoute(
  path: AppRoutes.serviceVacationServices,
  builder: (_, state) => ServiceVacationSelectServicesPage(
   draft: state.extra is ServiceVacationDraft ? state.extra as ServiceVacationDraft : null,
  ),
 ),
 GoRoute(
  path: AppRoutes.serviceVacationPeriod,
  builder: (_, state) {
   final extra = state.extra;
   if (extra is ({ServiceVacationDraft? draft, List<String> selectedServices})) {
    return ServiceVacationPeriodPage(
     draft: extra.draft,
     selectedServices: extra.selectedServices,
    );
   }
   return const ServiceVacationPeriodPage();
  },
 ),
 GoRoute(
  path: AppRoutes.serviceVacationBalance,
  builder: (_, state) {
   final extra = state.extra;
   if (extra is ({
    ServiceVacationDraft? draft,
    List<String> selectedServices,
    DateTime? deactivationDate,
    DateTime? resumeDate,
   })) {
    return ServiceVacationBalancePage(
     draft: extra.draft,
     selectedServices: extra.selectedServices,
     deactivationDate: extra.deactivationDate,
     resumeDate: extra.resumeDate,
    );
   }
   return const ServiceVacationBalancePage();
  },
 ),
 GoRoute(
  path: AppRoutes.serviceVacationReview,
  builder: (context, state) {
   final draft = state.extra is ServiceVacationDraft ? state.extra as ServiceVacationDraft : null;
   return ServiceVacationReviewPage(
    draft: draft,
    // Review -> Sign page
    onContinue: () => context.push(AppRoutes.serviceVacationSign, extra: draft),
   );
  },
 ),
 GoRoute(
  path: AppRoutes.serviceVacationSign,
  builder: (_, state) => ServiceVacationSignPage(
   // Sign -> Payment is handled inside the Sign page (context.push).
   draft: state.extra is ServiceVacationDraft ? state.extra as ServiceVacationDraft : null,
  ),
 ),
 GoRoute(
  path: AppRoutes.serviceVacationPayment,
  builder: (_, state) => ServiceVacationPaymentPage(
   draft: state.extra is ServiceVacationDraft ? state.extra as ServiceVacationDraft : null,
  ),
 ),
 GoRoute(
  path: AppRoutes.serviceVacationSubmitted,
  builder: (_, __) => const ServiceVacationSubmittedPage(),
 ),
 // E1: Mobile number not matched (UI page 10).
 // Open it from step 1 with: context.push(AppRoutes.serviceVacationMobileMismatch, extra: draft)
 GoRoute(
  path: AppRoutes.serviceVacationMobileMismatch,
  builder: (_, state) => ServiceVacationMobileMismatchPage(
   draft: state.extra is ServiceVacationDraft ? state.extra as ServiceVacationDraft : null,
  ),
 ),
 GoRoute(path: AppRoutes.transferOwnership, builder: (_, __) => const TransferOwnershipPage()),
 GoRoute(path: AppRoutes.packageUpgrade, builder: (_, __) => const PackageUpgradePage()),
 GoRoute(path: AppRoutes.termination, builder: (_, __) => const AdditionalRequestPage(title: 'Termination')),
 GoRoute(path: AppRoutes.refund, builder: (_, __) => const AdditionalRequestPage(title: 'Refund Request')),
 GoRoute(path: AppRoutes.general, builder: (_, __) => const AdditionalRequestPage(title: 'General Request')),
]);