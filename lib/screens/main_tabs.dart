import 'dart:async';

import 'package:flutter/material.dart';

import '../data/default_data.dart';
import '../models/transaction.dart';
import '../services/bank_service.dart';
import '../simulator/mock_bank.dart';
import '../widgets/common/bottom_nav_bar.dart';
import 'banks/banks_screen.dart';
import 'budgets/budgets_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'transactions/transactions_screen.dart';

class MainTabs extends StatefulWidget {
  final BankService accounts;
  final String tab;

  const MainTabs({super.key, required this.accounts, required this.tab});

  @override
  State<MainTabs> createState() {
    return _MainTabsState();
  }
}

class _MainTabsState extends State<MainTabs> {
  late final BankService accounts;
  late final MockBank simulator;
  StreamSubscription<Transaction>? subscription;

  @override
  void initState() {
    super.initState();
    accounts = widget.accounts;
    accounts.addListener(refresh);
    final hasAccounts = accounts.getBankAccounts().isNotEmpty;
    final interval = hasAccounts ? const Duration(minutes: 1) : defaultInterval;
    simulator = MockBank(accounts, interval: interval);
    startSimulator();
  }

  void startSimulator() {
    subscription =
        simulator.simulateTransactions().listen(accounts.processTransaction);
  }

  void toggleSimulator() {
    setState(() {
      if (subscription == null) {
        startSimulator();
      } else {
        subscription!.cancel();
        subscription = null;
      }
    });
  }

  void refresh() {
    // BankService notifies us when a form or the simulator changes the data.
    setState(() {});
  }

  @override
  void dispose() {
    subscription?.cancel();
    accounts.removeListener(refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int index = tabs.indexOf(widget.tab);
    if (index == -1) {
      index = 0;
    }
    // Keep the filters and scroll positions when switching tabs.
    final pages = IndexedStack(
      index: index,
      children: [
        DashboardScreen(
          accounts: accounts,
          active: subscription != null,
          onToggle: toggleSimulator,
        ),
        BanksScreen(accounts: accounts),
        TransactionsScreen(accounts: accounts),
        BudgetsScreen(accounts: accounts),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      bottomNavigationBar: BottomNavBar(selected: index),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SizedBox(width: 640, child: pages),
        ),
      ),
    );
  }
}
