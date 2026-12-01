import '../models/budget.dart';
import '../models/transaction.dart';

class BudgetService {
  final List<Budget> _budgets = [];

  List<Budget> get budgets => List.unmodifiable(_budgets);

  Budget? getBudgetById(String id) {
    for (final budget in _budgets) {
      if (budget.id == id) return budget;
    }
    return null;
  }

  Budget? getBudgetByCategory({
    required String categoryId,
    required int month,
    required int year,
  }) {
    for (final budget in _budgets) {
      if (budget.categoryId == categoryId &&
          budget.month == month &&
          budget.year == year) return budget;
    }
    return null;
  }

  void _validateDate(int month, int year) {
    if (month < 1 || month > 12) throw Exception('Invalid month');
    if (year < 1) throw Exception('Invalid year');
  }

  void addBudget({
    required String id,
    required String categoryId,
    required double limit,
    required int month,
    required int year,
  }) {
    if (id.trim().isEmpty) throw Exception('Budget ID cannot be empty');
    if (categoryId.trim().isEmpty) throw Exception('Category ID cannot be empty');
    if (limit <= 0) throw Exception('Budget limit must be greater than zero');
    _validateDate(month, year);
    if (getBudgetById(id) != null) throw Exception('Budget ID already exists');
    if (getBudgetByCategory(categoryId: categoryId, month: month, year: year) != null) {
      throw Exception('Budget for this category already exists');
    }
    _budgets.add(Budget(
      id: id, categoryId: categoryId, limit: limit, month: month, year: year,
    ));
  }

  void updateBudget({required String id, double? newLimit}) {
    final index = _budgets.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Budget not found');
    if (newLimit != null && newLimit <= 0) {
      throw Exception('Budget limit must be greater than zero');
    }
    if (newLimit != null) _budgets[index].limit = newLimit;
  }

  void deleteBudget(String id) {
    final index = _budgets.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Budget not found');
    _budgets.removeAt(index);
  }

  List<Budget> getBudgetsByMonth({required int month, required int year}) =>
      List.unmodifiable(_budgets.where((b) => b.month == month && b.year == year));

  double getCategorySpending({
    required String categoryId,
    required List<Transaction> transactions,
    required int month,
    required int year,
  }) =>
      transactions
          .where((t) =>
              t.categoryId == categoryId &&
              t.type == TransactionType.expense &&
              t.date.month == month &&
              t.date.year == year)
          .fold(0.0, (total, t) => total + t.amount);

  double getBudgetProgress({
    required String categoryId,
    required List<Transaction> transactions,
    required int month,
    required int year,
  }) {
    final budget = getBudgetByCategory(categoryId: categoryId, month: month, year: year);
    if (budget == null) throw Exception('Budget not found');
    return getCategorySpending(
      categoryId: categoryId, transactions: transactions, month: month, year: year,
    ) / budget.limit;
  }

  double getRemainingBudget({
    required String categoryId,
    required List<Transaction> transactions,
    required int month,
    required int year,
  }) {
    final budget = getBudgetByCategory(categoryId: categoryId, month: month, year: year);
    if (budget == null) throw Exception('Budget not found');
    return budget.limit - getCategorySpending(
      categoryId: categoryId, transactions: transactions, month: month, year: year,
    );
  }

  bool isBudgetExceeded({
    required String categoryId,
    required List<Transaction> transactions,
    required int month,
    required int year,
  }) =>
      getBudgetProgress(
        categoryId: categoryId, transactions: transactions, month: month, year: year,
      ) > 1;
}
