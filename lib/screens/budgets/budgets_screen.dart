import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/budget_category.dart';
import '../../models/transaction.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';
import '../../widgets/budgets/budget_summary.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/empty_card.dart';

class BudgetsScreen extends StatelessWidget {
  final BankService accounts;
  const BudgetsScreen({super.key, required this.accounts});

  @override
  Widget build(BuildContext context) {
    final budgets = accounts.budgets;
    final expenses = budgets.getCategories(type: TransactionType.expense);
    final activeBudgets = <BudgetCategory>[];
    for (final category in expenses) {
      if (category.monthlyLimit != null) {
        activeBudgets.add(category);
      }
    }
    final createButton = FilledButton.icon(
      style: FilledButton.styleFrom(
          backgroundColor: Colors.black, foregroundColor: Colors.white),
      onPressed: () {
        context.push('/home/budgets/create');
      },
      icon: const Icon(Icons.add),
      label: const Text('Create Budget'),
    );
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          const Expanded(
              child: Text('Budgets',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20))),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.black),
            onPressed: () {
              context.push('/home/budgets/categories');
            },
            icon: const Icon(Icons.category_outlined),
            label: const Text('Categories'),
          ),
        ]),
        const SizedBox(height: 14),
        if (activeBudgets.isEmpty)
          EmptyCard(
            Icons.pie_chart_outline,
            'No Monthly Budgets Yet',
            'Set a monthly spending limit for an expense category.',
            action: createButton,
          )
        else ...[
          BudgetSummary(budgets: budgets, showTitle: true),
          const SizedBox(height: 24),
          if (activeBudgets.length < expenses.length) ...[
            createButton,
            const SizedBox(height: 24),
          ],
          const Text('Category Budgets'),
          const SizedBox(height: 12),
        ],
        for (final category in activeBudgets)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: budgetCard(context, category),
          ),
      ],
    );
  }

  Widget budgetCard(BuildContext context, BudgetCategory category) {
    final budgets = accounts.budgets;
    final spent = budgets.getMonthlySpending(category.id);
    final limit = category.monthlyLimit!;
    final remaining = budgets.getRemainingBudget(category.id)!;
    final progress = budgets.getBudgetProgress(category.id)!;
    String status = '${formatMoney(remaining)} remaining';
    if (remaining < 0) {
      status = '${formatMoney(-remaining)} over budget';
    } else if (progress >= 90) {
      status += ' — Approaching limit';
    }
    final percentage = '${progress.round()}%';
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: () {
          context.push('/home/budgets/${category.id}/edit');
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CategoryIcon(category.icon),
                title: Text(category.name),
                subtitle:
                    Text('${formatMoney(spent)} of ${formatMoney(limit)}'),
                trailing: const Icon(Icons.edit_outlined, size: 18),
              ),
              const SizedBox(height: 8),
              budgetProgress(progress / 100, height: 8),
              const SizedBox(height: 10),
              Text('$percentage used • $status'),
            ],
          ),
        ),
      ),
    );
  }
}
