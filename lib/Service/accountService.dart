import '../models/account.dart';
import 'bankProviderService.dart';

class AccountService {
  final List<Account> _accounts = [];
  final BankProviderService _providerService;

  AccountService({required BankProviderService providerService})
      : _providerService = providerService;

  List<Account> get accounts => List.unmodifiable(_accounts);

  Account? getAccountById(String id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  List<Account> getAccountsByProvider(String providerId) =>
      List.unmodifiable(_accounts.where((a) => a.providerId == providerId));

  double get totalBalance =>
      _accounts.fold(0.0, (total, account) => total + account.balance);

  void updateAccount({
    required String id,
    String? name,
    String? accountNumber,
    double? balance,
  }) {
    final account = getAccountById(id);
    if (account == null) throw Exception('Account not found');
    if (name != null && name.trim().isEmpty) {
      throw Exception('Account name cannot be empty');
    }
    if (balance != null && balance < 0) {
      throw Exception('Balance cannot be negative');
    }

    if (name != null) account.name = name;
    if (accountNumber != null) account.accountNumber = accountNumber;
    if (balance != null) account.balance = balance;
  }

  void addAccount(Account account) {
    if (account.id.trim().isEmpty) {
      throw Exception('Account ID cannot be empty');
    }
    if (account.providerId.trim().isEmpty) {
      throw Exception('Provider ID cannot be empty');
    }
    if (_providerService.getProviderById(account.providerId) == null) {
      throw Exception('Bank provider not found');
    }
    if (account.name.trim().isEmpty) {
      throw Exception('Account name cannot be empty');
    }
    if (account.balance < 0) {
      throw Exception('Balance cannot be negative');
    }
    if (_accounts.any((a) => a.id == account.id)) {
      throw Exception('Account already exists');
    }
    _accounts.add(account);
  }
}
