import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const tabs = ['home', 'banks', 'transactions', 'budgets'];

class BottomNavBar extends StatelessWidget {
  final int selected;
  const BottomNavBar({super.key, required this.selected});

  NavigationDestination destination(String label, IconData icon) {
    return NavigationDestination(
      label: label,
      icon: Icon(icon, size: 22, color: Colors.grey.shade600),
      selectedIcon: Icon(icon, size: 22, color: Colors.black),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: SizedBox(
        width: 640,
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.white,
          indicatorColor: Colors.grey.shade200,
          selectedIndex: selected,
          onDestinationSelected: (index) {
            context.go('/home?tab=${tabs[index]}');
          },
          destinations: [
            destination('Dashboard', Icons.home_outlined),
            destination('Banks', Icons.account_balance_outlined),
            destination('Transactions', Icons.receipt_long_outlined),
            destination('Budgets', Icons.pie_chart_outline),
          ],
        ),
      ),
    );
  }
}
