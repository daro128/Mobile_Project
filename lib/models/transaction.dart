enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String accountId;
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime date;
  final String? categoryId;

  const Transaction({
    required this.id,
    required this.accountId,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
    this.categoryId,
  });

  bool isInMonth(DateTime month) =>
      date.year == month.year && date.month == month.month;
}

double addMoney(double left, double right) {
  final a = (left * 100).roundToDouble();
  final b = (right * 100).roundToDouble();
  final cents = a + b;
  if (cents.isFinite && a / 100 == left && b / 100 == right) {
    return cents / 100;
  }
  return left + right;
}
