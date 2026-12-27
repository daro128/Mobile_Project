import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/transaction.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../banks/provider_display.dart';
import '../common/category_icon.dart';

enum TransactionDay {
  today('Today'),
  yesterday('Yesterday'),
  earlier('Earlier');

  const TransactionDay(this.label);
  final String label;

  static TransactionDay fromDate(DateTime date, DateTime now) {
    if (DateUtils.isSameDay(date, now)) return TransactionDay.today;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (DateUtils.isSameDay(date, yesterday)) return TransactionDay.yesterday;
    return TransactionDay.earlier;
  }
}

Map<TransactionDay, List<Transaction>> groupTransactionsByDay(
  List<Transaction> history, {
  DateTime? referenceDate,
}) {
  final now = referenceDate ?? DateTime.now();
  final groups = <TransactionDay, List<Transaction>>{};
  for (final transaction in history.reversed) {
    final day = TransactionDay.fromDate(transaction.date, now);
    (groups[day] ??= []).add(transaction);
  }
  return groups;
}

class TransactionList extends StatelessWidget {
  final BankService accounts;
  final List<Transaction> transactions;
  final TransactionDay? groupDay;
  final bool preview;
  final bool hideAccount;

  const TransactionList({
    super.key,
    required this.accounts,
    required this.transactions,
    this.groupDay,
    this.preview = false,
    this.hideAccount = false,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('No transactions yet.', textAlign: TextAlign.center),
        ),
      );
    }

    return Card(
      color: Colors.white,
      child: Column(
        children: [
          for (int index = 0; index < transactions.length; index++) ...[
            if (index > 0) Divider(height: 1, color: Colors.grey.shade300),
            buildRow(context, transactions[index]),
          ],
        ],
      ),
    );
  }

  Widget buildRow(BuildContext context, Transaction transaction) {
    final account = accounts.getAccountById(transaction.accountId)!;
    final isIncome = transaction.type == TransactionType.income;
    final amount = formatMoney(transaction.amount);
    final description = transaction.description;

    String? categoryIcon;
    if (transaction.categoryId != null) {
      final category =
          accounts.budgets.getCategoryById(transaction.categoryId!);
      categoryIcon = category?.icon;
    }

    final group =
        groupDay ?? TransactionDay.fromDate(transaction.date, DateTime.now());
    final earlier = group == TransactionDay.earlier;
    final time = DateFormat('hh:mm a').format(transaction.date);
    String subtitle = time;
    if (preview || earlier) {
      final day =
          earlier ? DateFormat('MMM d').format(transaction.date) : group.label;
      subtitle = '$day, $time';
    }
    if (!hideAccount) {
      subtitle = '${account.name} • $subtitle';
    }
    if (!preview) {
      final bank = accounts.getProviderById(account.providerId)!;
      subtitle = '${bank.displayName} • $subtitle';
    }

    return ListTile(
      minTileHeight: preview ? 72 : 84,
      leading: CategoryIcon(categoryIcon,
          coffee: description.contains('Coffee'), size: 40),
      title: Text(description),
      subtitle: Text(subtitle),
      trailing: Text(isIncome ? '+$amount' : '-$amount'),
      onTap: () {
        context.push('/home/transactions/${transaction.id}');
      },
    );
  }
}
