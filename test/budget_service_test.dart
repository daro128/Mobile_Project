import 'package:bank_app/data/default_data.dart';
import 'package:bank_app/models/bank_account.dart';
import 'package:bank_app/models/transaction.dart';
import 'package:bank_app/services/bank_service.dart';
import 'package:bank_app/services/budget_service.dart';
import 'package:test/test.dart';

final november = DateTime(2026, 11);
final december = DateTime(2026, 12);

void main() {
  late BankService accounts;
  late BudgetService budgets;

  setUp(() {
    accounts = BankService();
    accounts.addDefaultProviders();
    accounts.addBankAccount(const BankAccount(
      id: 'a1',
      providerId: 'aba',
      name: 'Savings',
      type: AccountType.savings,
      balance: 1000,
    ));
    accounts.addBankAccount(const BankAccount(
      id: 'a2',
      providerId: 'acleda',
      name: 'Checking',
      type: AccountType.checking,
      balance: 500,
    ));
    budgets = accounts.budgets;
  });

  test('categories are read-only and start without limits', () {
    final categories = budgets.getCategories();
    expect(categories, defaultCategories);
    expect(budgets.getCategories(type: TransactionType.expense), hasLength(6));
    expect(budgets.getCategories(type: TransactionType.income), hasLength(2));
    expect(() => categories.clear(), throwsUnsupportedError);
    for (final category in categories) {
      expect(category.monthlyLimit, isNull);
    }
  });

  test('income is tracked but cannot have a spending limit', () {
    addTransaction(accounts, 'pay', 30,
        category: 'salary', type: TransactionType.income);
    final income = budgets.getMonthlyTotal('salary', TransactionType.income,
        referenceDate: november);
    expect(income, 30);
    expect(() => budgets.setMonthlyBudget('salary', 100), throwsException);
  });

  test('sets, edits and clears a limit without removing the category', () {
    budgets.setMonthlyBudget('food', 50);
    expect(budgets.getRemainingBudget('food'), 50);
    budgets.setMonthlyBudget('food', 70);
    expect(budgets.getRemainingBudget('food'), 70);
    budgets.setMonthlyBudget('food', null);
    final food = budgets.getCategoryById('food')!;
    expect(food.name, foodCategory.name);
    expect(food.monthlyLimit, isNull);
  });

  test('invalid limits and unknown categories leave the budget unchanged', () {
    budgets.setMonthlyBudget('food', 20);
    for (final limit in [0.0, -1.0, double.nan, double.infinity]) {
      expect(() => budgets.setMonthlyBudget('food', limit), throwsException);
    }
    expect(() => budgets.setMonthlyBudget('missing', 50), throwsException);
    expect(() => budgets.getMonthlySpending('missing'), throwsException);
    expect(budgets.getRemainingBudget('food'), 20);
  });

  test('combines accounts for the selected category, month and year', () {
    addTransaction(accounts, 't1', 20);
    addTransaction(accounts, 't2', 35,
        account: 'a2', date: DateTime(2026, 11, 30, 23, 59));
    addTransaction(accounts, 't3', 10, category: 'transport');
    addTransaction(accounts, 't4', 70, date: december);
    addTransaction(accounts, 't5', 50, date: DateTime(2025, 11));
    expect(budgets.getMonthlySpending('food', referenceDate: november), 55);
  });

  test('a new budget includes earlier spending in the same month', () {
    addTransaction(accounts, 't1', 30);
    expect(budgets.getMonthlySpending('food', referenceDate: november), 30);
    expect(budgets.getRemainingBudget('food', referenceDate: november), isNull);
    expect(budgets.getBudgetProgress('food', referenceDate: november), isNull);

    budgets.setMonthlyBudget('food', 120);
    expect(budgets.getRemainingBudget('food', referenceDate: november), 90);
    expect(budgets.getBudgetProgress('food', referenceDate: november), 25);
  });

  test('monthly summary updates after spending, editing and clearing', () {
    budgets.setMonthlyBudget('food', 20);
    budgets.setMonthlyBudget('transport', 50);
    addTransaction(accounts, 't1', 30);
    addTransaction(accounts, 't2', 5, category: 'transport');
    addTransaction(accounts, 't3', 40, date: december);

    final summary = budgets.summarizeBudgets(referenceDate: november);
    expect(summary.total, 70);
    expect(summary.spent, 35);
    expect(summary.remaining, 35);
    expect(summary.exceeded, 1);

    budgets.setMonthlyBudget('food', 35);
    expect(budgets.summarizeBudgets(referenceDate: november).exceeded, 0);
    budgets.setMonthlyBudget('food', null);
    final afterClear = budgets.summarizeBudgets(referenceDate: november);
    expect(afterClear.total, 50);
    expect(afterClear.spent, 5);
    expect(afterClear.remaining, 45);
    expect(accounts.getTransactions(), hasLength(3));
  });

  test('warns only after spending exceeds the limit', () {
    budgets.setMonthlyBudget('food', 0.30);
    addTransaction(accounts, 't1', 0.10);
    addTransaction(accounts, 't2', 0.20);
    expect(budgets.getBudgetProgress('food', referenceDate: november), 100);
    expect(budgets.getRemainingBudget('food', referenceDate: november), 0);
    expect(budgets.isBudgetExceeded('food', referenceDate: november), isFalse);

    addTransaction(accounts, 't3', 0.05);
    expect(budgets.getRemainingBudget('food', referenceDate: november), -0.05);
    expect(budgets.isBudgetExceeded('food', referenceDate: november), isTrue);
  });

  test('keeps history and the recurring limit when moving to a new month', () {
    budgets.setMonthlyBudget('food', 100);
    addTransaction(accounts, 't1', 90);

    expect(budgets.getRemainingBudget('food', referenceDate: december), 100);
    addTransaction(accounts, 't2', 15, date: december);

    expect(budgets.getRemainingBudget('food', referenceDate: december), 85);
    expect(budgets.getRemainingBudget('food', referenceDate: november), 10);
    expect(accounts.getTransactions(), hasLength(2));
  });
}

void addTransaction(
  BankService accounts,
  String id,
  double amount, {
  String account = 'a1',
  String category = 'food',
  DateTime? date,
  TransactionType type = TransactionType.expense,
}) {
  final transaction = Transaction(
    id: id,
    accountId: account,
    amount: amount,
    categoryId: category,
    type: type,
    date: date ?? november,
    description: 'Test transaction',
  );
  accounts.processTransaction(transaction);
}
