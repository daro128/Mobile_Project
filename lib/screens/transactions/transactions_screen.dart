import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/transaction.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/banks/provider_display.dart';
import '../../widgets/common/empty_card.dart';
import '../../widgets/dashboard/balance_card.dart';
import '../../widgets/transactions/transaction_list.dart';

class TransactionsScreen extends StatefulWidget {
  final BankService accounts;

  const TransactionsScreen({
    super.key,
    required this.accounts,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionType? selectedType;
  String? providerId;
  String? accountId;
  String? categoryId;
  DateTime? selectedMonth;

  // Reset all filters
  void resetFilters() {
    setState(() {
      selectedType = null;
      providerId = null;
      accountId = null;
      categoryId = null;
      selectedMonth = null;
    });
  }

  // Reusable dropdown
  Widget filterDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return SizedBox(
      width: 150,
      child: DropdownButton<T>(
        value: items.any((item) => item.value == value) ? value : null,
        hint: Text(hint),
        isExpanded: true,
        items: [
          DropdownMenuItem<T>(
            value: null,
            child: Text(hint),
          ),
          ...items,
        ],
        onChanged: onChanged,
      ),
    );
  }

  // Filter section
  Widget buildFilters(List<DateTime> months) {
    final service = widget.accounts;
    final banks = service.getBankProviders();
    final bankAccounts = service.getAccountsByProvider(providerId);
    final categories = service.budgets.getCategories(type: selectedType);

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        // Type filter
        filterDropdown<TransactionType>(
          value: selectedType,
          hint: 'All types',
          items: const [
            DropdownMenuItem(
              value: TransactionType.income,
              child: Text('Income'),
            ),
            DropdownMenuItem(
              value: TransactionType.expense,
              child: Text('Expenses'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              selectedType = value;
              categoryId = null;
            });
          },
        ),

        // Bank filter
        filterDropdown<String>(
          value: providerId,
          hint: 'All banks',
          items: [
            for (final bank in banks)
              DropdownMenuItem(
                value: bank.id,
                child: Text(
                  bank.displayName,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() {
              providerId = value;
              accountId = null;
            });
          },
        ),

        // Account filter
        filterDropdown<String>(
          value: accountId,
          hint: 'All accounts',
          items: [
            for (final account in bankAccounts)
              DropdownMenuItem(
                value: account.id,
                child: Text(
                  account.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() {
              accountId = value;
            });
          },
        ),

        // Category filter
        filterDropdown<String>(
          value: categoryId,
          hint: 'All categories',
          items: [
            for (final category in categories)
              DropdownMenuItem(
                value: category.id,
                child: Text(
                  category.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            setState(() {
              categoryId = value;
            });
          },
        ),

        // Month filter
        filterDropdown<DateTime>(
          value: selectedMonth,
          hint: 'All months',
          items: [
            for (final month in months)
              DropdownMenuItem(
                value: month,
                child: Text(
                  DateFormat.yMMM().format(month),
                ),
              ),
          ],
          onChanged: (value) {
            setState(() {
              selectedMonth = value;
            });
          },
        ),

        // Reset button
        TextButton(
          onPressed: resetFilters,
          child: const Text('Reset'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.accounts;
    final months = service.getTransactionMonths();

    // Get filtered transactions
    final history = service.getTransactions(
      type: selectedType,
      providerId: providerId,
      accountId: accountId,
      categoryId: categoryId,
      month: selectedMonth,
    );

    final summary = service.summarizeTransactions(history);
    final groups = groupTransactionsByDay(history);
    final net = summary.net;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Transactions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // No transactions
        if (months.isEmpty) ...[
          const SizedBox(height: 24),
          const EmptyCard(
            Icons.access_time,
            'No Transactions Yet',
            'Add an account and turn on the simulator on the Dashboard.',
          ),
        ] else ...[
          const SizedBox(height: 14),

          // Balance summary
          BalanceCard(
            title: 'Net Flow',
            amount: net > 0 ? '+${formatMoney(net)}' : formatMoney(net),
            leftLabel: 'Total Income',
            leftValue: '+${formatMoney(summary.income)}',
            rightLabel: 'Expenses',
            rightValue: '-${formatMoney(summary.expenses)}',
          ),

          const SizedBox(height: 12),

          // Filters
          buildFilters(months),

          // No matching results
          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Center(
                child: Text('No matching transactions'),
              ),
            ),

          // Display transactions by day
          for (final group in groups.entries) ...[
            const SizedBox(height: 20),
            Text(group.key.label.toUpperCase()),
            const SizedBox(height: 8),
            TransactionList(
              key: ValueKey(group.key),
              groupDay: group.key,
              accounts: service,
              transactions: group.value,
            ),
          ],
        ],
      ],
    );
  }
}
