class BankProvider {
  final String id;
  final String name;
  final String description;
  final bool isCustom;

  const BankProvider({
    required this.id,
    required this.name,
    this.description = '',
    this.isCustom = false,
  });
}
