import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/transaction.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/banks/provider_display.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/details_card.dart';
import '../../widgets/common/panel.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final BankService accounts;
  final Transaction transaction;
  const TransactionDetailsScreen(this.accounts, this.transaction, {super.key});

  @override
  Widget build(BuildContext context) {
    final account = accounts.getAccountById(transaction.accountId)!;
    final bank = accounts.getProviderById(account.providerId)!;
    final income = transaction.type == TransactionType.income;
    final type = income ? 'Income' : 'Expense';
    final amount = formatMoney(transaction.amount);
    final category = transaction.categoryId == null
        ? null
        : accounts.budgets.getCategoryById(transaction.categoryId!);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          child: Column(
            children: [
              CategoryIcon(category?.icon,
                  coffee: transaction.description.contains('Coffee'), size: 52),
              const SizedBox(height: 12),
              Text(transaction.description, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(income ? '+$amount' : '-$amount'),
              ),
              const SizedBox(height: 8),
              Text('$type • View-Only'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        DetailsCard('Transaction Information', [
          InfoRow('Transaction ID', transaction.id),
          InfoRow('Transaction Type', type),
          InfoRow('Bank Provider', bank.displayName),
          InfoRow('Bank Account', account.name),
          if (category != null) InfoRow('$type Category', category.name),
          InfoRow('Date', DateFormat('MMM d, yyyy').format(transaction.date)),
          InfoRow('Time', DateFormat('hh:mm a').format(transaction.date)),
          const InfoRow('Source', 'MockBank Simulator'),
        ]),
        const SizedBox(height: 24),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Transaction Details'),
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
