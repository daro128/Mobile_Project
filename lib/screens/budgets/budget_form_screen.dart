import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/budget_category.dart';
import '../../models/transaction.dart';
import '../../services/budget_service.dart';
import '../../utils/format_money.dart';
import '../../utils/snackbar.dart';
import '../../widgets/budgets/budget_summary.dart';
import '../../widgets/common/category_icon.dart';
import '../../widgets/common/details_card.dart';
import '../../widgets/common/item_tile.dart';
import '../../widgets/common/panel.dart';

class BudgetFormScreen extends StatefulWidget {
  final BudgetService budgets;
  final BudgetCategory? category;
  final VoidCallback onSaved;
  const BudgetFormScreen(this.budgets,
      {super.key, this.category, required this.onSaved});

  @override
  State<BudgetFormScreen> createState() {
    return BudgetFormScreenState();
  }
}

class BudgetFormScreenState extends State<BudgetFormScreen> {
  final formKey = GlobalKey<FormState>();
  final List<BudgetCategory> availableCategories = [];
  String? categoryId;
  String limitInput = '';

  void refreshSpending(String? changedCategoryId) {
    if (mounted && categoryId == changedCategoryId) {
      setState(() {});
    }
  }

  bool get editing {
    return widget.category != null;
  }

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    if (category != null) {
      categoryId = category.id;
      limitInput = category.monthlyLimit!.toStringAsFixed(2);
      return;
    }

    final expenses =
        widget.budgets.getCategories(type: TransactionType.expense);
    for (final expense in expenses) {
      if (expense.monthlyLimit == null) {
        availableCategories.add(expense);
      }
    }
    if (availableCategories.isNotEmpty) {
      categoryId = availableCategories.first.id;
    }
  }

  String? validateLimit(String? input) {
    final limit = parseMoney(input ?? '');
    if (limit == null) {
      return 'Enter a valid amount with up to two decimal places.';
    }
    if (limit <= 0) {
      return r'Budget limit must be greater than $0.00.';
    }
    return null;
  }

  void saveBudget() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    widget.budgets.setMonthlyBudget(categoryId!, parseMoney(limitInput)!);
    widget.onSaved();
    final message = editing
        ? 'Budget updated successfully.'
        : 'Budget created successfully.';
    context.pop();
    showSuccess(context, message);
  }

  Widget categoryField() {
    final category = widget.category;
    if (category != null) {
      return ItemTile(
        CategoryIcon(category.icon),
        category.name,
        'Current limit: ${formatMoney(category.monthlyLimit!)}',
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: categoryId,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Expense Category'),
      items: [
        for (final option in availableCategories)
          DropdownMenuItem(value: option.id, child: Text(option.name)),
      ],
      onChanged: (value) {
        if (value != null && value != categoryId) {
          setState(() {
            categoryId = value;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (categoryId == null) {
      content = const Text('Every expense category already has a budget. '
          'Go back and select a budget to edit its limit.');
    } else {
      final spent = widget.budgets.getMonthlySpending(categoryId!);
      final limit = parseMoney(limitInput) ?? 0.0;
      final limitLabel = editing
          ? 'New Monthly Budget Limit (USD)'
          : 'Monthly Budget Limit (USD)';

      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Form(
            key: formKey,
            child: Column(
              children: [
                categoryField(),
                const SizedBox(height: 18),
                TextFormField(
                  initialValue: limitInput,
                  decoration: InputDecoration(
                    errorMaxLines: 3,
                    labelText: limitLabel,
                    hintText: '0.00',
                    prefixText: r'$ ',
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: validateLimit,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (value) {
                    // The preview changes as the user types.
                    setState(() {
                      limitInput = value;
                    });
                  },
                ),
              ],
            ),
          ),
          if (!editing)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Panel(child: InfoRow('Budget Period', 'Monthly')),
            ),
          const SizedBox(height: 24),
          budgetPreview(spent, limit),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: Text(editing ? 'Edit Budget' : 'Create Budget'),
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
      bottomNavigationBar: categoryId == null
          ? null
          : SafeArea(
              child: Center(
                heightFactor: 1,
                child: Container(
                  width: 640,
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white),
                    onPressed: saveBudget,
                    child: Text(editing ? 'Save Changes' : 'Save Budget'),
                  ),
                ),
              ),
            ),
    );
  }

  Widget budgetPreview(double spent, double limit) {
    final remaining = addMoney(limit, -spent);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(editing ? 'Updated Budget Preview' : 'Budget Preview'),
          const SizedBox(height: 12),
          InfoRow(
            editing ? 'Current Monthly Spending' : 'Current Category Spending',
            formatMoney(spent),
          ),
          const SizedBox(height: 10),
          if (!editing) ...[
            InfoRow('Entered Budget Limit', formatMoney(limit)),
            Divider(color: Colors.grey.shade300, height: 18),
          ],
          InfoRow(
            editing ? 'New Remaining Budget' : 'Estimated Remaining',
            formatMoney(remaining),
          ),
          if (editing) ...[
            const SizedBox(height: 12),
            budgetProgress(
              limit <= 0 ? 0 : spent / limit,
              height: 8,
            ),
          ],
        ],
      ),
    );
  }
}
