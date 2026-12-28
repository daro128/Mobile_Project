import 'dart:async';
import 'dart:math';

import '../data/default_data.dart';
import '../models/transaction.dart';
import '../services/bank_service.dart';

class MockBank {
  final BankService _accounts;
  final Duration interval;
  final Random _random;

  int _nextId = 1;
  Timer? _timer;

  MockBank(
    this._accounts, {
    this.interval = defaultInterval,
    Random? random,
  }) : _random = random ?? Random() {
    if (interval <= Duration.zero) {
      throw Exception('Simulation interval must be positive');
    }
  }

  late final StreamController<Transaction> _controller =
      StreamController<Transaction>.broadcast(
    onListen: start,
    onCancel: stop,
  );

  Stream<Transaction> simulateTransactions() {
    return _controller.stream;
  }

  void start() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(interval, (timer) {
      generateTransaction();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void generateTransaction() {
    final accounts = _accounts.getBankAccounts();

    if (accounts.isEmpty) {
      return;
    }

    final account = accounts[_random.nextInt(accounts.length)];

    TransactionType type = TransactionType.income;

    if (account.balance > 0 && _random.nextBool()) {
      type = TransactionType.expense;
    }

    final categories = _accounts.budgets.getCategories(type: type);

    if (categories.isEmpty) {
      return;
    }

    final category = categories[_random.nextInt(categories.length)];

    double amount;

    if (type == TransactionType.expense) {
      amount = (1 + _random.nextInt(6000)) / 100;

      if (amount > account.balance) {
        amount = account.balance;
      }
    } else {
      amount = (1000 + _random.nextInt(49000)) / 100;
    }

    final transaction = Transaction(
      id: '${_nextId++}',
      accountId: account.id,
      amount: amount,
      type: type,
      description: transactionDescription(category.id),
      date: DateTime.now(),
      categoryId: category.id,
    );

    _controller.add(transaction);
  }
}
