enum AccountType {
  savings('Savings Account'),
  checking('Checking Account'),
  business('Business Account'),
  wallet('Digital Wallet');

  final String label;
  const AccountType(this.label);
}

class BankAccount {
  final String id;
  final String providerId;
  final String name;
  final AccountType type;
  final double balance;

  const BankAccount({
    required this.id,
    required this.providerId,
    required this.name,
    required this.type,
    required this.balance,
  });
}
