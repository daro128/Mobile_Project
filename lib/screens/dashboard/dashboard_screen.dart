import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bank_provider.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/banks/account_tile.dart';
import '../../widgets/budgets/budget_summary.dart';
import '../../widgets/common/empty_card.dart';
import '../../widgets/dashboard/balance_card.dart';
import '../../widgets/dashboard/simulator_button.dart';
import '../../widgets/transactions/transaction_list.dart';

class DashboardScreen extends StatelessWidget {
  final BankService accounts;
  final bool active;
  final VoidCallback onToggle;

  const DashboardScreen(
      {super.key,
      required this.accounts,
      required this.active,
      required this.onToggle});

  Future<void> addFirstAccount(BuildContext context) async {
    final providers = accounts.getBankProviders();
    BankProvider? bank;
    if (providers.isEmpty) {
      bank = await context.push<BankProvider>('/home/banks/add');
    } else {
      bank = providers.first;
    }
    if (context.mounted && bank != null) {
      context.push('/home/banks/${bank.id}/add-account');
    }
  }

  Widget sectionHeader(
      BuildContext context, String title, String link, String tab) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.black),
            onPressed: () {
              context.go('/home?tab=$tab');
            },
            child: Text(link),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recent = accounts.getTransactions().reversed.take(3).toList();
    final bankAccounts = accounts.getBankAccounts();
    final providers = accounts.getBankProviders();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Text(
              'PocketBank',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            SimulatorButton(active: active, onToggle: onToggle),
          ],
        ),
        const SizedBox(height: 14),
        BalanceCard(
          title: 'Total Balance',
          amount: formatMoney(accounts.getTotalBalance()),
          leftLabel: 'Bank Accounts',
          leftValue: '${bankAccounts.length} Tracked',
          rightLabel: 'Bank Providers',
          rightValue: '${providers.length} Active',
        ),
        if (bankAccounts.isEmpty) ...[
          const SizedBox(height: 24),
          EmptyCard(
            Icons.account_balance_outlined,
            'Start Your Local Simulation',
            'Add your first bank account to start simulating transactions.',
            action: FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.black, foregroundColor: Colors.white),
              onPressed: () {
                addFirstAccount(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Your First Bank Account',
                  textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Recent Transactions'),
          const SizedBox(height: 8),
        ] else ...[
          sectionHeader(context, 'Bank Accounts', 'View All', 'banks'),
          for (final account in bankAccounts.take(2))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AccountTile(
                account: account,
                provider: accounts.getProviderById(account.providerId),
                onTap: () {
                  context.push(
                      '/home/banks/${account.providerId}/accounts/${account.id}');
                },
              ),
            ),
          sectionHeader(context, 'Monthly Budget', 'View Budgets', 'budgets'),
          BudgetSummary(budgets: accounts.budgets),
          sectionHeader(
              context, 'Recent Transactions', 'View All', 'transactions'),
        ],
        TransactionList(
          accounts: accounts,
          transactions: recent,
          preview: true,
        ),
      ],
    );
  }
}
