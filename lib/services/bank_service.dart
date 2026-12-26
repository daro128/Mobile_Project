import 'package:flutter/foundation.dart';

import '../data/default_data.dart' show defaultProviders;
import '../models/bank_account.dart';
import '../models/bank_provider.dart';
import '../models/transaction.dart';
import '../utils/format_money.dart';
import '../utils/provider_name.dart';
import 'budget_service.dart';

class BankService extends ChangeNotifier {
  final List<BankProvider> _providers = [];
  final List<BankAccount> _accounts = [];
  final List<Transaction> _transactions = [];

  late final BudgetService budgets;

  BankService() {
    budgets = BudgetService(_transactions);
    budgets.addListener(notifyListeners);
  }

  @override
  void dispose() {
    budgets.dispose();
    super.dispose();
  }

  // Bank providers
  List<BankProvider> getAvailableProviders() {
    final List<BankProvider> available = [];
    for (final provider in defaultProviders) {
      if (validateProvider(selected: provider) == null) {
        available.add(provider);
      }
    }
    return List.unmodifiable(available);
  }

  bool _matchesProviderName(BankProvider provider, String input) {
    return provider.name.trim().toLowerCase() == input ||
        provider.displayName.trim().toLowerCase() == input;
  }

  // A null selection means the user chose Other Bank.
  String? validateProvider({BankProvider? selected, String customName = ''}) {
    const duplicate = 'This bank provider already exists.';
    if (selected != null) {
      if (selected.id.trim().isEmpty) {
        return 'Provider ID cannot be empty.';
      }
      if (getProviderById(selected.id) != null) {
        return duplicate;
      }
    }

    final name = (selected?.name ?? customName).trim().toLowerCase();
    if (name.isEmpty) {
      return 'Enter a custom bank name.';
    }
    if (selected == null || selected.isCustom) {
      // Reserve both the short and full names of built-in banks.
      for (final provider in defaultProviders) {
        if (_matchesProviderName(provider, name)) {
          return duplicate;
        }
      }
    }
    for (final provider in _providers) {
      if (_matchesProviderName(provider, name)) {
        return duplicate;
      }
    }
    return null;
  }

  String _generateCustomProviderId() {
    int id = DateTime.now().microsecondsSinceEpoch;
    while (getProviderById('custom-$id') != null) {
      id++;
    }
    return 'custom-$id';
  }

  BankProvider createBankProvider({
    BankProvider? selected,
    String customName = '',
  }) {
    final provider = selected ??
        BankProvider(
          id: _generateCustomProviderId(),
          name: customName.trim(),
          isCustom: true,
        );
    addBankProvider(provider);
    return provider;
  }

  void addDefaultProviders() {
    for (final provider in defaultProviders) {
      addBankProvider(provider);
    }
  }

  void addBankProvider(BankProvider provider) {
    final error = validateProvider(selected: provider);
    if (error != null) {
      throw FormatException(error);
    }
    _providers.add(provider);
    notifyListeners();
  }

  List<BankProvider> getBankProviders() {
    return List.unmodifiable(_providers);
  }

  BankProvider? getProviderById(String id) {
    for (final provider in _providers) {
      if (provider.id == id) {
        return provider;
      }
    }
    return null;
  }

  // bank accounts
  void addBankAccount(BankAccount account) {
    if (getProviderById(account.providerId) == null) {
      throw Exception('Unknown provider');
    }
    if (account.id.trim().isEmpty || getAccountById(account.id) != null) {
      throw Exception('Account ID must be non-empty and unique');
    }
    if (account.name.trim().isEmpty) {
      throw Exception('Account name cannot be empty');
    }
    if (!account.balance.isFinite || account.balance < 0) {
      throw Exception('Initial balance must be finite and non-negative');
    }
    _accounts.add(account);
    notifyListeners();
  }

  int _requireAccountIndex(String id) {
    for (int index = 0; index < _accounts.length; index++) {
      if (_accounts[index].id == id) {
        return index;
      }
    }
    throw Exception('Unknown account');
  }

  List<BankAccount> getBankAccounts() {
    return List.unmodifiable(_accounts);
  }

  List<BankAccount> getAccountsByProvider(String? providerId) {
    if (providerId == null) return getBankAccounts();

    final List<BankAccount> result = [];
    for (final account in _accounts) {
      if (account.providerId == providerId) {
        result.add(account);
      }
    }
    return List.unmodifiable(result);
  }

  BankAccount? getAccountById(String id) {
    for (final account in _accounts) {
      if (account.id == id) {
        return account;
      }
    }
    return null;
  }

  double getTotalBalance({String? providerId}) {
    double total = 0;
    for (final account in _accounts) {
      if (providerId == null || account.providerId == providerId) {
        total = addMoney(total, account.balance);
      }
    }
    return total;
  }

  // transactions
  void processTransaction(Transaction transaction) {
    if (transaction.id.trim().isEmpty ||
        getTransactionById(transaction.id) != null) {
      throw Exception('Transaction ID must be non-empty and unique');
    }
    final index = _requireAccountIndex(transaction.accountId);
    final account = _accounts[index];
    if (transaction.description.trim().isEmpty) {
      throw Exception('Transaction description cannot be empty');
    }
    final amount = transaction.amount;
    if (!amount.isFinite || amount <= 0) {
      throw Exception('Transaction amount must be finite and positive');
    }

    final isExpense = transaction.type == TransactionType.expense;
    final categoryId = transaction.categoryId;
    if (isExpense && categoryId == null) {
      throw Exception('Expenses require a category');
    }
    if (categoryId != null) {
      final category = budgets.getCategoryById(categoryId);
      if (category == null) {
        throw Exception('Unknown category');
      }
      if (category.type != transaction.type) {
        throw Exception('Category type must match the transaction type.');
      }
    }

    double balance;
    if (isExpense) {
      if (amount > account.balance) {
        throw Exception('Insufficient balance');
      }
      balance = addMoney(account.balance, -amount);
    } else {
      balance = addMoney(account.balance, amount);
    }
    if (!balance.isFinite) {
      throw Exception('Balance overflow');
    }

    // Commit both changes only after every check has passed.
    _accounts[index] = BankAccount(
      id: account.id,
      providerId: account.providerId,
      name: account.name,
      type: account.type,
      balance: balance,
    );
    _transactions.add(transaction);
    notifyListeners();
  }

  Transaction? getTransactionById(String id) {
    for (final transaction in _transactions) {
      if (transaction.id == id) {
        return transaction;
      }
    }
    return null;
  }

  List<Transaction> getTransactions({
    String? providerId,
    String? accountId,
    String? categoryId,
    TransactionType? type,
    DateTime? month,
  }) {
    final List<Transaction> result = [];
    for (final transaction in _transactions) {
      // Skip a transaction when it does not match a selected filter.
      if (accountId != null && transaction.accountId != accountId) {
        continue;
      }
      if (categoryId != null && transaction.categoryId != categoryId) {
        continue;
      }
      if (type != null && transaction.type != type) {
        continue;
      }
      if (month != null && !transaction.isInMonth(month)) {
        continue;
      }
      if (providerId != null) {
        final account = getAccountById(transaction.accountId);
        if (account == null || account.providerId != providerId) {
          continue;
        }
      }
      result.add(transaction);
    }
    return List.unmodifiable(result);
  }

  List<Transaction> getTransactionsByAccount(String accountId) {
    return getTransactions(accountId: accountId);
  }

  // Keep every month available even when other filters hide all its entries.
  List<DateTime> getTransactionMonths() {
    final months = <DateTime>{};
    for (final transaction in _transactions) {
      final date = transaction.date;
      months.add(DateTime(date.year, date.month));
    }
    return months.toList()..sort((a, b) => b.compareTo(a));
  }

  ({double income, double expenses, double net}) summarizeTransactions(
    List<Transaction> history,
  ) {
    double income = 0;
    double expenses = 0;

    for (final transaction in history.reversed) {
      if (transaction.type == TransactionType.income) {
        income = addMoney(income, transaction.amount);
      } else {
        expenses = addMoney(expenses, transaction.amount);
      }
    }

    return (
      income: income,
      expenses: expenses,
      net: addMoney(income, -expenses),
    );
  }

  double getMonthlyTotal(TransactionType type, DateTime month) {
    final transactions = getTransactions(type: type, month: month);
    double total = 0;
    for (final transaction in transactions) {
      total = addMoney(total, transaction.amount);
    }
    return total;
  }
}
