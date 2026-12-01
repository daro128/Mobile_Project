import 'package:test/test.dart';
import '../lib/models/transaction.dart';
import '../lib/service/budgetService.dart';

void main() {
  group('BudgetService', () {
    test('adds a monthly category budget', () {
      final service = BudgetService();
      service.addBudget(
          id: 'B1', categoryId: 'C1', limit: 500, month: 11, year: 2026);
      expect(service.budgets.length, 1);
      expect(service.budgets.first.limit, 500);
    });

    test('rejects duplicate budget ID and category-month budget', () {
      final service = BudgetService();
      service.addBudget(
          id: 'B1', categoryId: 'C1', limit: 500, month: 11, year: 2026);
      expect(
          () => service.addBudget(
              id: 'B1', categoryId: 'C2', limit: 300, month: 11, year: 2026),
          throwsException);
      expect(
          () => service.addBudget(
              id: 'B2', categoryId: 'C1', limit: 300, month: 11, year: 2026),
          throwsException);
    });

    test('rejects invalid limit, month, and year', () {
      final service = BudgetService();
      expect(
          () => service.addBudget(
              id: 'B1', categoryId: 'C1', limit: 0, month: 11, year: 2026),
          throwsException);
      expect(
          () => service.addBudget(
              id: 'B2', categoryId: 'C1', limit: 100, month: 13, year: 2026),
          throwsException);
      expect(
          () => service.addBudget(
              id: 'B3', categoryId: 'C1', limit: 100, month: 11, year: 0),
          throwsException);
    });

    test('updates and deletes a budget', () {
      final service = BudgetService();
      service.addBudget(
          id: 'B1', categoryId: 'C1', limit: 500, month: 11, year: 2026);
      service.updateBudget(id: 'B1', newLimit: 800);
      expect(service.budgets.first.limit, 800);
      service.deleteBudget('B1');
      expect(service.budgets, isEmpty);
    });

    test('calculates spending, progress, remaining amount, and overspending',
        () {
      final service = BudgetService();
      service.addBudget(
          id: 'B1', categoryId: 'C1', limit: 500, month: 11, year: 2026);
      final transactions = [
        Transaction(
            id: 'T1',
            accountId: 'A1',
            categoryId: 'C1',
            type: TransactionType.expense,
            amount: 600,
            date: DateTime(2026, 11, 5)),
        Transaction(
            id: 'T2',
            accountId: 'A1',
            categoryId: 'C1',
            type: TransactionType.income,
            amount: 200,
            date: DateTime(2026, 11, 6)),
        Transaction(
            id: 'T3',
            accountId: 'A1',
            categoryId: 'C1',
            type: TransactionType.expense,
            amount: 50,
            date: DateTime(2026, 10, 5)),
      ];
      expect(
          service.getCategorySpending(
              categoryId: 'C1',
              transactions: transactions,
              month: 11,
              year: 2026),
          600);
      expect(
          service.getBudgetProgress(
              categoryId: 'C1',
              transactions: transactions,
              month: 11,
              year: 2026),
          1.2);
      expect(
          service.getRemainingBudget(
              categoryId: 'C1',
              transactions: transactions,
              month: 11,
              year: 2026),
          -100);
      expect(
          service.isBudgetExceeded(
              categoryId: 'C1',
              transactions: transactions,
              month: 11,
              year: 2026),
          true);
    });

    test('returns zero spending when there are no matching expenses', () {
      final service = BudgetService();
      service.addBudget(
          id: 'B1', categoryId: 'C1', limit: 500, month: 11, year: 2026);
      expect(
          service.getCategorySpending(
              categoryId: 'C1', transactions: [], month: 11, year: 2026),
          0);
    });
  });
}
