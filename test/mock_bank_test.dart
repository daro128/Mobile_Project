import 'dart:math';

import 'package:bank_app/data/default_data.dart';
import 'package:bank_app/models/bank_account.dart';
import 'package:bank_app/models/transaction.dart';
import 'package:bank_app/services/bank_service.dart';
import 'package:bank_app/simulator/mock_bank.dart';
import 'package:test/test.dart';

const interval = Duration(milliseconds: 2);

void main() {
  const abaSavings = BankAccount(
    id: 'a1',
    providerId: 'aba',
    name: 'Savings',
    type: AccountType.savings,
    balance: 1000,
  );
  late BankService accounts;
  late Stream<Transaction> stream;

  setUp(() {
    accounts = BankService();
    accounts.addBankProvider(aba);
    final bank =
        MockBank(accounts, interval: interval, random: LastChoiceRandom());
    stream = bank.simulateTransactions();
  });

  test('uses a five-second interval and rejects invalid intervals', () {
    expect(MockBank(accounts).interval, const Duration(seconds: 5));
    expect(() => MockBank(accounts, interval: Duration.zero), throwsException);
    expect(() => MockBank(accounts, interval: -interval), throwsException);
  });

  test('waits for the first account before sending transactions', () async {
    final events = <Transaction>[];
    final subscription = stream.listen(events.add);
    try {
      await Future.delayed(const Duration(milliseconds: 10));
      expect(events, isEmpty);
      accounts.addBankAccount(abaSavings);
      final first = await stream.first;
      expect(first.accountId, abaSavings.id);
    } finally {
      await subscription.cancel();
    }
  });

  test('uses a new account without restarting the simulator', () async {
    accounts.addBankAccount(abaSavings);
    final nextTwo = stream.take(2).toList();
    await stream.first;
    accounts.addBankAccount(const BankAccount(
      id: 'new',
      providerId: 'aba',
      name: 'Daily',
      type: AccountType.wallet,
      balance: 0,
    ));

    final events = await nextTwo;
    expect(events.first.accountId, abaSavings.id);
    expect(events.last.accountId, 'new');
    expect(events.last.type, TransactionType.income);
    expect(events.last.amount, greaterThan(0));
  });

  test('limits expenses to the balance and updates the budget warning',
      () async {
    accounts.addBankAccount(const BankAccount(
      id: 'a',
      providerId: 'aba',
      name: 'Savings',
      type: AccountType.savings,
      balance: 20,
    ));
    final budgets = accounts.budgets;
    budgets.setMonthlyBudget('others', 10);
    final expense = await stream.first;
    expect(expense.type, TransactionType.expense);
    expect(expense.amount, 20);
    expect(accounts.getTotalBalance(), 20);

    accounts.processTransaction(expense);
    expect(accounts.getTotalBalance(), 0);
    expect(
        budgets.getBudgetProgress('others', referenceDate: expense.date), 200);
    expect(budgets.isBudgetExceeded('others', referenceDate: expense.date),
        isTrue);

    final income = await stream.first;
    expect(income.type, TransactionType.income);
    expect(income.categoryId, freelanceCategory.id);
  });

  test('listeners share valid income and expenses with unique IDs', () async {
    accounts.addBankAccount(abaSavings);
    final bank = MockBank(accounts, interval: interval, random: Random(42));
    final transactions = bank.simulateTransactions();

    // One listener saves each transaction while the other collects the same events.
    final subscription = transactions.listen(accounts.processTransaction);
    final events = await transactions.take(20).toList();
    await subscription.cancel();

    expect(accounts.getTransactions(), events);
    expect(accounts.getTransactions(type: TransactionType.income), isNotEmpty);
    expect(accounts.getTransactions(type: TransactionType.expense), isNotEmpty);
    for (final event in events) {
      final category = accounts.budgets.getCategoryById(event.categoryId!)!;
      expect(category.type, event.type);
      expect(event.description, transactionDescription(category.id));
    }
  });

  test('stops when the last listener leaves and resumes without skipping IDs',
      () async {
    accounts.addBankAccount(abaSavings);
    final first = await stream.first;
    await Future.delayed(const Duration(milliseconds: 10));
    final next = await stream.first;
    expect(first.id, '1');
    expect(next.id, '2');
  });

  test('starting twice still stops the timer when the subscription ends',
      () async {
    accounts.addBankAccount(abaSavings);
    final bank = MockBank(accounts, interval: interval);
    final transactions = bank.simulateTransactions();
    final firstEvent = transactions.first;
    bank.start();
    final first = await firstEvent;
    accounts.processTransaction(first);

    // A second timer would keep generating IDs while the bank is paused.
    await Future.delayed(const Duration(milliseconds: 20));
    final second = await transactions.first;
    accounts.processTransaction(second);

    expect(first.id, '1');
    expect(second.id, '2');
    expect(accounts.getTransactions(), [first, second]);
  });
}

// Always pick the last available item and request the largest expense.
class LastChoiceRandom implements Random {
  @override
  bool nextBool() {
    return true;
  }

  @override
  int nextInt(int max) {
    return max - 1;
  }

  @override
  double nextDouble() {
    return 0.99;
  }
}
