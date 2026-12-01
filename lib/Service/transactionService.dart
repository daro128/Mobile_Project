
import '../models/transaction.dart';
import 'accountService.dart';
import 'categoryService.dart';

class TransactionService {
  final List<Transaction> _transactions = [];
  final AccountService _accountService;
  final CategoryService _categoryService;

  TransactionService({
    required AccountService accountService,
    required CategoryService categoryService,
  })  : _accountService = accountService,
        _categoryService = categoryService;

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  Transaction? getTransactionById(String id) {
    for (final transaction in _transactions) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }

  void _validate(Transaction transaction) {
    if (transaction.id.trim().isEmpty) {
      throw Exception('Transaction ID cannot be empty');
    }

    if (transaction.accountId.trim().isEmpty ||
        _accountService.getAccountById(transaction.accountId) == null) {
      throw Exception('Account not found');
    }

    final category =
        _categoryService.getCategoryById(transaction.categoryId);

    if (category == null) {
      throw Exception('Category not found');
    }

    if (category.type.name != transaction.type.name) {
      throw Exception('Category type does not match transaction type');
    }

    if (transaction.amount <= 0) {
      throw Exception('Transaction amount must be greater than zero');
    }
  }

  void addTransaction(Transaction transaction) {
    _validate(transaction);

    if (_transactions.any((item) => item.id == transaction.id)) {
      throw Exception('Transaction ID already exists');
    }

    _transactions.add(transaction);
  }

  void updateTransaction({
    required String id,
    double? amount,
    String? categoryId,
    TransactionType? type,
    DateTime? date,
    String? note,
  }) {
    final transaction = getTransactionById(id);

    if (transaction == null) {
      throw Exception('Transaction not found');
    }

    if (amount != null && amount <= 0) {
      throw Exception('Transaction amount must be greater than zero');
    }

    final newCategoryId = categoryId ?? transaction.categoryId;
    final newType = type ?? transaction.type;

    final category = _categoryService.getCategoryById(newCategoryId);

    if (category == null) {
      throw Exception('Category not found');
    }

    if (category.type.name != newType.name) {
      throw Exception('Category type does not match transaction type');
    }

    if (amount != null) transaction.amount = amount;
    if (categoryId != null) transaction.categoryId = categoryId;
    if (type != null) transaction.type = type;
    if (date != null) transaction.date = date;
    if (note != null) transaction.note = note;
  }

  void deleteTransaction(String id) {
    final index = _transactions.indexWhere((t) => t.id == id);

    if (index == -1) {
      throw Exception('Transaction not found');
    }

    _transactions.removeAt(index);
  }

  List<Transaction> getTransactionsByAccount(String accountId) =>
      List.unmodifiable(_transactions.where((t) => t.accountId == accountId));

  List<Transaction> getTransactionsByCategory(String categoryId) =>
      List.unmodifiable(_transactions.where((t) => t.categoryId == categoryId));

  List<Transaction> getTransactionsByType(TransactionType type) =>
      List.unmodifiable(_transactions.where((t) => t.type == type));

  List<Transaction> getTransactionsByMonth({
    required int month,
    required int year,
  }) =>
      List.unmodifiable(_transactions.where(
        (t) => t.date.month == month && t.date.year == year,
      ));

  double getTotalIncome({required int month, required int year}) =>
      _totalByType(TransactionType.income, month, year);

  double getTotalExpense({required int month, required int year}) =>
      _totalByType(TransactionType.expense, month, year);

  double _totalByType(TransactionType type, int month, int year) =>
      _transactions
          .where((t) =>
              t.type == type && t.date.month == month && t.date.year == year)
          .fold(0.0, (total, t) => total + t.amount);
}
