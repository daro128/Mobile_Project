import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bank_provider.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/banks/account_tile.dart';
import '../../widgets/common/details_card.dart';
import '../../widgets/common/panel.dart';
import '../../widgets/transactions/transaction_list.dart';

class ProviderDetailsScreen extends StatefulWidget {
  final BankService accounts;
  final BankProvider bank;

  const ProviderDetailsScreen(
    this.accounts,
    this.bank, {
    super.key,
  });

  @override
  State<ProviderDetailsScreen> createState() {
    return ProviderDetailsScreenState();
  }
}

class ProviderDetailsScreenState extends State<ProviderDetailsScreen> {
  void refreshProvider(String providerId) {
    if (mounted && widget.bank.id == providerId) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.accounts;
    final bank = widget.bank;
    final bankAccounts = accounts.getAccountsByProvider(bank.id);
    final total = accounts.getTotalBalance(providerId: bank.id);

    final history =
        accounts.getTransactions(providerId: bank.id).reversed.take(3).toList();

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bank.name),
              const SizedBox(height: 16),
              const Text('Combined Balance'),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(formatMoney(total)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text('Accounts (${bankAccounts.length})'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.black, foregroundColor: Colors.white),
              onPressed: () {
                context.push(
                  '/home/banks/${bank.id}/add-account',
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Account'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (bankAccounts.isEmpty) const Text('No accounts yet.'),
        for (final account in bankAccounts)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AccountTile(
              account: account,
              onTap: () {
                context.push(
                  '/home/banks/${bank.id}/accounts/${account.id}',
                );
              },
            ),
          ),
        const SizedBox(height: 24),
        const Text('Recent Transactions'),
        const SizedBox(height: 8),
        TransactionList(
          accounts: accounts,
          transactions: history,
          preview: true,
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Provider Details'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 640,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class AccountDetailsScreen extends StatefulWidget {
  final BankService accounts;
  final String accountId;

  const AccountDetailsScreen(this.accounts, this.accountId, {super.key});

  @override
  State<AccountDetailsScreen> createState() {
    return AccountDetailsScreenState();
  }
}

class AccountDetailsScreenState extends State<AccountDetailsScreen> {
  bool showAll = false;

  void refreshAccount(String accountId) {
    if (mounted && widget.accountId == accountId) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.accounts;
    final account = accounts.getAccountById(widget.accountId);
    final Widget content;
    if (account == null) {
      content = const Text('Account not found.');
    } else {
      final bank = accounts.getProviderById(account.providerId);
      final history = accounts.getTransactions(accountId: account.id);
      final recent = history.reversed;
      final visibleTransactions = showAll ? recent : recent.take(3);

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailsCard(account.name, [
            InfoRow('Bank', bank?.name ?? 'Unknown Bank'),
            InfoRow('Account Type', account.type.label),
            InfoRow('Current Balance', formatMoney(account.balance)),
          ]),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Text('Transaction History')),
              if (history.length > 3)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  onPressed: () {
                    setState(() {
                      showAll = !showAll;
                    });
                  },
                  child: Text(showAll ? 'Show Less' : 'View All'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TransactionList(
            accounts: accounts,
            transactions: visibleTransactions.toList(),
            preview: true,
            hideAccount: true,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Account Details'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 640,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
