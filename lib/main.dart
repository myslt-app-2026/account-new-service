import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
void main() => runApp(const ProviderScope(child: AccountServicesApp()));
class AccountServicesApp extends StatelessWidget {
 const AccountServicesApp({super.key});
 @override
 Widget build(BuildContext context) => MaterialApp.router(
 title: 'Account Services Demo', debugShowCheckedModeBanner: false,
 theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0056A6)), useMaterial3: true),
 routerConfig: appRouter,
 builder: (context, child) => Column(children: [Expanded(child: child!), const Material(color: Color(0xFFFFF1C2), child: SafeArea(top: false, child: Padding(padding: EdgeInsets.all(5), child: Text('DEMO • No live SLT requests or payments', textAlign: TextAlign.center))))]),
 );
}
