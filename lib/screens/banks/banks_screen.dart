import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bank_provider.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/banks/provider_display.dart';
import '../../widgets/common/empty_card.dart';
import '../../widgets/common/item_tile.dart';
import '../../widgets/dashboard/balance_card.dart';

class BanksScreen extends StatelessWidget {
  final BankService accounts;
  const BanksScreen({super.key, required this.accounts});

  @override
  Widget build(BuildContext context) {
    final providers = accounts.getBankProviders();
    final accountCount = accounts.getBankAccounts().length;
    final addProviderButton = FilledButton.icon(
      style: FilledButton.styleFrom(
          backgroundColor: Colors.black, foregroundColor: Colors.white),
      onPressed: () {
        context.push('/home/banks/add');
      },
      icon: const Icon(Icons.add, size: 20),
      label: const Text('Add Provider'),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Banks',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(height: 14),
        BalanceCard(
          title: 'Combined Balance',
          amount: formatMoney(accounts.getTotalBalance()),
          leftLabel: 'Total Providers',
          leftValue: '${providers.length}',
          rightLabel: 'Total Accounts',
          rightValue: '$accountCount',
        ),
        const SizedBox(height: 24),
        if (providers.isEmpty)
          EmptyCard(
            Icons.account_balance_outlined,
            'No Bank Providers Yet',
            'Add a provider to start tracking your accounts.',
            action: addProviderButton,
          )
        else ...[
          addProviderButton,
          const SizedBox(height: 24),
          const Text('Bank Providers'),
          for (final bank in providers) providerTile(context, bank),
        ],
      ],
    );
  }

  Widget providerTile(BuildContext context, BankProvider bank) {
    final count = accounts.getAccountsByProvider(bank.id).length;
    final total = accounts.getTotalBalance(providerId: bank.id);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: ItemTile(
        providerIcon(bank),
        bank.displayName,
        count == 1 ? '1 account' : '$count accounts',
        amount: formatMoney(total),
        onTap: () {
          context.push('/home/banks/${bank.id}');
        },
      ),
    );
  }
}
