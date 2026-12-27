import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/transaction.dart';
import '../../services/budget_service.dart';
import '../../widgets/common/category_icon.dart';

class CategoriesScreen extends StatelessWidget {
  final BudgetService budgets;
  const CategoriesScreen(this.budgets, {super.key});

  Widget categoryList(TransactionType type) {
    final categories = budgets.getCategories(type: type);
    return Card(
      color: Colors.white,
      child: Column(
        children: [
          for (final category in categories)
            ListTile(
              leading: CategoryIcon(category.icon, size: 36),
              title: Text(category.name),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Expenses'),
        const SizedBox(height: 8),
        categoryList(TransactionType.expense),
        const SizedBox(height: 20),
        const Text('Income'),
        const SizedBox(height: 8),
        categoryList(TransactionType.income),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Categories'),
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
