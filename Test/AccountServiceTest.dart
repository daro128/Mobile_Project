import 'package:test/test.dart';
import '../lib/models/account.dart';
import '../lib/models/bank_provider.dart';
import '../lib/service/accountService.dart';
import '../lib/service/bankProviderService.dart';

void main() {
  group('AccountService', () {
    test('adds an account under a provider', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      service.addAccount(Account(
        id: 'A1',
        providerId: 'P1',
        name: 'Savings',
        accountNumber: '1234',
        balance: 500,
      ));
      expect(service.accounts.length, 1);
      expect(service.getAccountById('A1')!.providerId, 'P1');
      expect(service.getAccountById('A1')!.balance, 500);
    });

    test('updates account fields directly through the service', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      service.addAccount(Account(
        id: 'A1',
        providerId: 'P1',
        name: 'Savings',
        balance: 500,
      ));
      service.updateAccount(id: 'A1', name: 'Checking', balance: 900);
      expect(service.getAccountById('A1')!.name, 'Checking');
      expect(service.getAccountById('A1')!.balance, 900);
    });

    test('allows multiple accounts under one provider', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      service.addAccount(
          Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      service.addAccount(
          Account(id: 'A2', providerId: 'P1', name: 'Checking', balance: 300));
      expect(service.getAccountsByProvider('P1').length, 2);
    });

    test('calculates total balance across providers', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      providers.addProvider(BankProvider(id: 'P2', name: 'ACLEDA'));
      final service = AccountService(providerService: providers);

      service.addAccount(
          Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      service.addAccount(
          Account(id: 'A2', providerId: 'P2', name: 'Personal', balance: 250));
      expect(service.totalBalance, 750);
    });

    test('rejects account with unknown provider', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      expect(
          () => service.addAccount(
                Account(
                    id: 'A1', providerId: 'P9', name: 'Savings', balance: 500),
              ),
          throwsException);
    });

    test('rejects empty account name', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      expect(
          () => service.addAccount(
                Account(id: 'A1', providerId: 'P1', name: ' ', balance: 500),
              ),
          throwsException);
    });

    test('rejects negative balance', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      expect(
          () => service.addAccount(
                Account(
                    id: 'A1', providerId: 'P1', name: 'Savings', balance: -1),
              ),
          throwsException);
    });

    test('rejects duplicate account ID', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      service.addAccount(
          Account(id: 'A1', providerId: 'P1', name: 'Savings', balance: 500));
      expect(
          () => service.addAccount(
                Account(
                    id: 'A1', providerId: 'P1', name: 'Checking', balance: 100),
              ),
          throwsException);
    });

    test('account list cannot be modified directly', () {
      final providers = BankProviderService();
      providers.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      final service = AccountService(providerService: providers);

      expect(
          () => service.accounts.add(
                Account(
                    id: 'A1', providerId: 'P1', name: 'Savings', balance: 100),
              ),
          throwsUnsupportedError);
    });
  });
}
