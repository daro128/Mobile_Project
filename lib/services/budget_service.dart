import '../data/default_data.dart';
import '../models/budget_category.dart';
import '../models/transaction.dart';
import '../utils/format_money.dart';

class BudgetService {
  final Iterable<Transaction> _history;
  // Only the monthly limits can change.
  final List<BudgetCategory> _categories =
      List<BudgetCategory>.of(defaultCategories, growable: false);

  BudgetService(this._history);

  List<BudgetCategory> getCategories({TransactionType? type}) {
    final List<BudgetCategory> result = [];
    for (final category in _categories) {
      if (type == null || category.type == type) {
        result.add(category);
      }
    }
    return List.unmodifiable(result);
  }

  BudgetCategory? getCategoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  BudgetCategory _requireCategory(String id) {
    final category = getCategoryById(id);
    if (category == null) {
      throw Exception('Unknown category');
    }
    return category;
  }

  // A null limit clears the budget and keeps the category.
  void setMonthlyBudget(String id, double? limit) {
    final category = _requireCategory(id);
    if (limit != null) {
      if (category.isIncome) {
        throw Exception('Only expense categories can have a budget.');
      }
      if (!limit.isFinite || limit <= 0) {
        throw Exception('Monthly limit must be finite and positive');
      }
    }

    final index = _categories.indexOf(category);
    _categories[index] = BudgetCategory(
      id: category.id,
      name: category.name,
      icon: category.icon,
      type: category.type,
      monthlyLimit: limit,
    );
  }

  double getMonthlySpending(String id, {DateTime? referenceDate}) {
    return getMonthlyTotal(id, TransactionType.expense,
        referenceDate: referenceDate);
  }

  double getMonthlyTotal(String id, TransactionType type,
      {DateTime? referenceDate}) {
    _requireCategory(id);
    final month = referenceDate ?? DateTime.now();
    double total = 0;
    for (final transaction in _history) {
      if (transaction.categoryId == id &&
          transaction.type == type &&
          transaction.isInMonth(month)) {
        total = addMoney(total, transaction.amount);
      }
    }
    return total;
  }

  double? getRemainingBudget(String id, {DateTime? referenceDate}) {
    final category = _requireCategory(id);
    final limit = category.monthlyLimit;
    if (limit == null) {
      return null;
    }

    final spent = getMonthlySpending(id, referenceDate: referenceDate);
    return addMoney(limit, -spent);
  }

  double? getBudgetProgress(String id, {DateTime? referenceDate}) {
    final category = _requireCategory(id);
    final limit = category.monthlyLimit;
    if (limit == null) {
      return null;
    }

    final spent = getMonthlySpending(id, referenceDate: referenceDate);
    return spent / limit * 100;
  }

  bool isBudgetExceeded(String id, {DateTime? referenceDate}) {
    final remaining = getRemainingBudget(id, referenceDate: referenceDate);
    return remaining != null && remaining < 0;
  }

  ({double total, double spent, double remaining, int exceeded})
      summarizeBudgets({DateTime? referenceDate}) {
    final month = referenceDate ?? DateTime.now();
    double total = 0;
    double spent = 0;
    int exceeded = 0;
    for (final category in _categories) {
      final limit = category.monthlyLimit;
      if (limit == null) {
        continue;
      }
      final spending = getMonthlySpending(category.id, referenceDate: month);
      total = addMoney(total, limit);
      spent = addMoney(spent, spending);
      if (spending > limit) {
        exceeded++;
      }
    }
    return (
      total: total,
      spent: spent,
      remaining: addMoney(total, -spent),
      exceeded: exceeded,
    );
  }
}
