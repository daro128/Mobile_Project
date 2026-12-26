import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'routes.dart';
import 'services/bank_service.dart';

void main() {
  runApp(const PocketBankApp());
}

class PocketBankApp extends StatefulWidget {
  const PocketBankApp({super.key});

  @override
  State<PocketBankApp> createState() {
    return _PocketBankAppState();
  }
}

class _PocketBankAppState extends State<PocketBankApp> {
  final accounts = BankService();
  late final GoRouter router;

  @override
  void initState() {
    super.initState();
    router = createRouter(accounts);
  }

  @override
  void dispose() {
    router.dispose();
    accounts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PocketBank',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
