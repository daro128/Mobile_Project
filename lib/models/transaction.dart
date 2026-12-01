enum TransactionType { income, expense }

class Transaction {
  String id;
  String accountId;
  String categoryId;
  TransactionType type;
  double amount;
  DateTime date;
  String? note;

  Transaction({
    required this.id,
    required this.accountId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.date,
    this.note,
  });
}
