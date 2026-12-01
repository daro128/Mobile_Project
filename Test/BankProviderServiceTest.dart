import 'package:test/test.dart';
import '../lib/models/bank_provider.dart';
import '../lib/service/bankProviderService.dart';

void main() {
  group('BankProviderService', () {
    test('adds and retrieves a provider', () {
      final service = BankProviderService();
      service.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      expect(service.providers.length, 1);
      expect(service.getProviderById('P1')!.name, 'ABA');
    });

    test('updates provider name through the service', () {
      final service = BankProviderService();
      service.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      service.updateProvider(id: 'P1', newName: 'ABA Bank');
      expect(service.getProviderById('P1')!.name, 'ABA Bank');
    });

    test('rejects empty provider name', () {
      final service = BankProviderService();
      expect(() => service.addProvider(BankProvider(id: 'P1', name: '  ')),
          throwsException);
    });

    test('rejects duplicate provider ID', () {
      final service = BankProviderService();
      service.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      expect(() => service.addProvider(BankProvider(id: 'P1', name: 'ACLEDA')),
          throwsException);
    });

    test('rejects duplicate provider name regardless of case', () {
      final service = BankProviderService();
      service.addProvider(BankProvider(id: 'P1', name: 'ABA'));
      expect(() => service.addProvider(BankProvider(id: 'P2', name: 'aba')),
          throwsException);
    });

    test('provider list cannot be modified directly', () {
      final service = BankProviderService();
      expect(() => service.providers.add(BankProvider(id: 'P1', name: 'ABA')),
          throwsUnsupportedError);
    });
  });
}
