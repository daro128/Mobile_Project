import 'transaction.dart';

class BudgetCategory {
  final String id;
  final String name;
  final String icon;
  final TransactionType type;
  final double? monthlyLimit;

  const BudgetCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.type = TransactionType.expense,
    this.monthlyLimit,
  });

  bool get isIncome {
    return type == TransactionType.income;
  }
}
