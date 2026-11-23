import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'pages/package_upgrade_page.dart';
import 'pages/reconnection_page.dart';
import 'pages/relocation_page.dart';
import 'pages/service_vacation_page.dart';
import 'pages/services_page.dart';
import 'pages/transfer_ownership_page.dart';
import 'routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: AccountServicesApp()));
}

final _router = GoRouter(
  initialLocation: AppRoutes.services,
  routes: [
    GoRoute(
      path: AppRoutes.services,
      builder: (context, state) => const ServicesPage(),
    ),
    GoRoute(
      path: AppRoutes.reconnection,
      builder: (context, state) => const ReconnectionPage(),
    ),
    GoRoute(
      path: AppRoutes.relocation,
      builder: (context, state) => const RelocationPage(),
    ),
    GoRoute(
      path: AppRoutes.transferOwnership,
      builder: (context, state) => const TransferOwnershipPage(),
    ),
    GoRoute(
      path: AppRoutes.packageUpgrade,
      builder: (context, state) => const PackageUpgradePage(),
    ),
    GoRoute(
      path: AppRoutes.serviceVacation,
      builder: (context, state) => const ServiceVacationPage(),
    ),
  ],
);

class AccountServicesApp extends StatelessWidget {
  const AccountServicesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SLT Account Services',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005DAA),
          primary: const Color(0xFF005DAA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
