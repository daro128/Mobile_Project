import 'package:bank_app/data/default_data.dart';
import 'package:bank_app/models/bank_account.dart';
import 'package:bank_app/models/bank_provider.dart';
import 'package:bank_app/models/transaction.dart';
import 'package:bank_app/services/bank_service.dart';
import 'package:test/test.dart';

void main() {
  late BankService service;
  final abaSavings = createAccount(id: 'a1', balance: 1000);
  final acledaChecking = createAccount(
    id: 'a2',
    provider: 'acleda',
    name: 'Checking',
    type: AccountType.checking,
    balance: 500,
  );

  setUp(() {
    service = BankService();
  });

  tearDown(() {
    service.dispose();
  });

  test('loads default providers without creating accounts', () {
    expect(service.getBankProviders(), isEmpty);
    service.addDefaultProviders();
    expect(service.getBankProviders(), defaultProviders);
    expect(service.getAvailableProviders(), isEmpty);
    expect(service.getBankAccounts(), isEmpty);
    expect(service.getTotalBalance(), 0);
  });

  test('available providers exclude saved banks and preserve their order', () {
    expect(service.getAvailableProviders(), defaultProviders);
    expect(service.createBankProvider(selected: wing), wing);
    expect(service.getAvailableProviders(), [aba, acleda, canadia, sathapana]);
    expect(() => service.createBankProvider(selected: wing),
        throwsFormatException);
  });

  test('custom providers get unique IDs and trimmed names', () {
    final first = service.createBankProvider(customName: '  Local Bank  ');
    final second = service.createBankProvider(customName: 'Credit Union');
    expect(first.id, startsWith('custom-'));
    expect(second.id, isNot(first.id));
    expect(first.name, 'Local Bank');
    expect(first.description, '');
    expect(first.isCustom, isTrue);
    expect(service.getBankProviders(), [first, second]);
    expect(service.getAvailableProviders(), defaultProviders);
  });

  test('blank, reserved and duplicate names are rejected before saving', () {
    final local = service.createBankProvider(customName: 'Local Bank');
    for (final name in ['  ', ' aba ', 'ABA Bank', ' loCAL bANK ']) {
      expect(service.validateProvider(customName: name), isNotNull);
      expect(() => service.createBankProvider(customName: name),
          throwsFormatException);
    }
    expect(service.getBankProviders(), [local]);
  });

  test('rejects blank provider fields and duplicate IDs or names', () {
    service.addBankProvider(aba);
    for (final provider in const [
      BankProvider(id: ' ', name: 'New Bank'),
      BankProvider(id: 'new', name: ' '),
      BankProvider(id: 'aba', name: 'Other Bank'),
      BankProvider(id: 'other', name: ' aBa '),
    ]) {
      expect(() => service.addBankProvider(provider), throwsFormatException);
    }
    expect(service.getBankProviders(), [aba]);
  });

  test('groups accounts and totals balances by provider to the cent', () {
    service.addDefaultProviders();
    final first = createAccount(balance: 0.10);
    final second = createAccount(id: 'a3', balance: 0.20);
    service.addBankAccount(first);
    service.addBankAccount(second);
    service.addBankAccount(acledaChecking);

    expect(service.getAccountsByProvider('aba'), [first, second]);
    expect(service.getAccountById('a2'), acledaChecking);
    expect(service.getTotalBalance(providerId: 'aba'), 0.30);
    expect(service.getTotalBalance(providerId: 'acleda'), 500);
    expect(service.getTotalBalance(), 500.30);
  });

  test('rejects invalid accounts without changing the balance', () {
    service.addBankProvider(aba);
    service.addBankAccount(abaSavings);
    for (final account in [
      createAccount(provider: 'missing'),
      createAccount(id: ' '),
      createAccount(name: ' '),
      createAccount(id: 'a1'),
      createAccount(balance: -1),
      createAccount(balance: double.nan),
      createAccount(balance: double.infinity),
    ]) {
      expect(() => service.addBankAccount(account), throwsException);
    }
    expect(service.getBankAccounts(), [abaSavings]);
    expect(service.getTotalBalance(), 1000);
  });

  group('Transactions', () {
    setUp(() {
      service.addDefaultProviders();
      service.addBankAccount(abaSavings);
      service.addBankAccount(acledaChecking);
    });

    test('credits income and allows spending the full account balance', () {
      final income =
          createTransaction(type: TransactionType.income, category: null);
      service.processTransaction(income);
      expect(service.getAccountById('a1')!.balance, 1025);
      final expense = createTransaction(id: 't2', accountId: 'a2', amount: 500);
      service.processTransaction(expense);
      expect(service.getAccountById('a2')!.balance, 0);
      expect(service.getTotalBalance(), 1025);
    });

    test('an overdraft leaves the balance and transaction ID available', () {
      final overdraft = createTransaction(amount: 1000.01);
      expect(() => service.processTransaction(overdraft), throwsException);
      expect(service.getTotalBalance(), 1500);
      expect(service.getTransactions(), isEmpty);
      service.processTransaction(createTransaction());
      expect(service.getTotalBalance(), 1475);
    });

    test('rejects duplicate transaction IDs across accounts', () {
      final lunch = createTransaction();
      final duplicate = createTransaction(accountId: 'a2');
      service.processTransaction(lunch);
      expect(() => service.processTransaction(duplicate), throwsException);
      expect(service.getTransactions(), [lunch]);
      expect(service.getAccountById('a2')!.balance, 500);
    });

    test('rejects invalid fields, amounts and mismatched categories', () {
      for (final transaction in [
        createTransaction(id: ' '),
        createTransaction(description: ' '),
        createTransaction(accountId: 'missing'),
        createTransaction(amount: 0),
        createTransaction(amount: -1),
        createTransaction(amount: double.nan),
        createTransaction(amount: double.infinity),
        createTransaction(category: null),
        createTransaction(category: 'missing'),
        createTransaction(category: 'salary'),
        createTransaction(type: TransactionType.income),
      ]) {
        expect(() => service.processTransaction(transaction), throwsException);
      }
      expect(service.getTransactions(), isEmpty);
      expect(service.getTotalBalance(), 1500);
    });

    test('rejects a deposit that would overflow the balance', () {
      service.addBankAccount(createAccount(balance: double.maxFinite));
      final deposit = createTransaction(
        accountId: 'new',
        type: TransactionType.income,
        category: null,
        amount: double.maxFinite,
      );
      expect(() => service.processTransaction(deposit), throwsException);
      expect(service.getTransactions(), isEmpty);
    });

    test('filters history and totals income and expenses by month', () {
      final lunch = createTransaction();
      final ride =
          createTransaction(id: 't2', accountId: 'a2', category: 'transport');
      final salary = createTransaction(
          id: 't3', type: TransactionType.income, category: 'salary');
      service.processTransaction(lunch);
      service.processTransaction(ride);
      service.processTransaction(salary);

      expect(service.getTransactions(), [lunch, ride, salary]);
      expect(service.getTransactionById('t2'), ride);
      expect(service.getTransactions(providerId: 'aba'), [lunch, salary]);
      expect(service.getTransactions(accountId: 'a2'), [ride]);
      expect(service.getTransactions(categoryId: 'food'), [lunch]);
      expect(service.getTransactions(type: TransactionType.income), [salary]);
      expect(service.getTransactions(month: DateTime(2026, 12)), isEmpty);
      expect(service.getMonthlyTotal(TransactionType.expense, lunch.date), 50);
      expect(service.getMonthlyTotal(TransactionType.income, lunch.date), 25);
    });

    test('callers cannot change bank lists directly', () {
      expect(() => service.getBankProviders().clear(), throwsUnsupportedError);
      expect(() => service.getBankAccounts().clear(), throwsUnsupportedError);
      expect(() => service.getTransactions().clear(), throwsUnsupportedError);
    });
  });
}

BankAccount createAccount({
  String id = 'new',
  String provider = 'aba',
  String name = 'Savings',
  AccountType type = AccountType.savings,
  double balance = 100,
}) {
  return BankAccount(
    id: id,
    providerId: provider,
    name: name,
    type: type,
    balance: balance,
  );
}

Transaction createTransaction({
  String id = 't1',
  String accountId = 'a1',
  double amount = 25,
  TransactionType type = TransactionType.expense,
  String? category = 'food',
  String description = 'Lunch',
}) {
  return Transaction(
    id: id,
    accountId: accountId,
    amount: amount,
    type: type,
    description: description,
    date: DateTime(2026, 11, 18),
    categoryId: category,
  );
}
