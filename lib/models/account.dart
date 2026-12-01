class Account {
  String id;
  String providerId;
  String name;
  String? accountNumber;
  double balance;

  Account({
    required this.id,
    required this.providerId,
    required this.name,
    this.accountNumber,
    required this.balance,
  });
}
