import 'package:test/test.dart';
import '../lib/models/account.dart';
import '../lib/models/bank_provider.dart';
import '../lib/models/category.dart';
import '../lib/models/transaction.dart';
import '../lib/service/accountService.dart';
import '../lib/service/bankProviderService.dart';
import '../lib/service/categoryService.dart';
import '../lib/service/transactionService.dart';

void main() {
  group('TransactionService', () {
    test('records an expense linked to an account and category', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      ));
      expect(service.transactions.length, 1);
      expect(service.getTransactionsByAccount('A1').length, 1);
    });

    test('recording an expense does not change the manually entered account balance', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      ));
      expect(accounts.getAccountById('A1')!.balance, 500);
    });

    test('rejects transaction with unknown account', () {
      final accounts = AccountService(providerService: BankProviderService());
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      expect(() => service.addTransaction(Transaction(
        id: 'T1', accountId: 'A9', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      )), throwsException);
    });

    test('rejects non-positive amount', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      expect(() => service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 0, date: DateTime(2026, 11, 18),
      )), throwsException);
    });

    test('rejects unknown category', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));

      expect(() => service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      )), throwsException);
    });

    test('rejects category with wrong transaction type', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      expect(() => service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.income, amount: 100, date: DateTime(2026, 11, 18),
      )), throwsException);
    });

    test('rejects duplicate transaction ID', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      final item = Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      );
      service.addTransaction(item);
      expect(() => service.addTransaction(item), throwsException);
    });

    test('updates transaction and deletes it', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);

      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Food', type: CategoryType.expense));

      service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.expense, amount: 100, date: DateTime(2026, 11, 18),
      ));
      service.updateTransaction(id: 'T1', amount: 75, note: 'Lunch');
      expect(service.getTransactionById('T1')!.amount, 75);
      expect(service.getTransactionById('T1')!.note, 'Lunch');
      service.deleteTransaction('T1');
      expect(service.transactions, isEmpty);
    });

    test('calculates monthly income and expenses', () {
      final providers = BankProviderService();
      final accounts = AccountService(providerService: providers);
      final categories = CategoryService();
      final service = TransactionService(accountService: accounts, categoryService: categories);
      
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      accounts.addAccount(Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      categories.addCategory(Category(id: 'C1', name: 'Salary', type: CategoryType.income));
      categories.addCategory(Category(id: 'C2', name: 'Food', type: CategoryType.expense));

      service.addTransaction(Transaction(
        id: 'T1', accountId: 'A1', categoryId: 'C1',
        type: TransactionType.income, amount: 200, date: DateTime(2026, 11, 5),
      ));
      service.addTransaction(Transaction(
        id: 'T2', accountId: 'A1', categoryId: 'C2',
        type: TransactionType.expense, amount: 50, date: DateTime(2026, 11, 10),
      ));
      expect(service.getTotalIncome(month: 11, year: 2026), 200);
      expect(service.getTotalExpense(month: 11, year: 2026), 50);
    });
  });
}
