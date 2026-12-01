import '../models/bank_provider.dart';

class BankProviderService {
  final List<BankProvider> _providers = [];

  List<BankProvider> get providers => List.unmodifiable(_providers);

  BankProvider? getProviderById(String id) {
    for (final provider in _providers) {
      if (provider.id == id) return provider;
    }
    return null;
  }

  void updateProvider({required String id, required String newName}) {
    final provider = getProviderById(id);
    if (provider == null) throw Exception('Provider not found');
    if (newName.trim().isEmpty) throw Exception('Provider name cannot be empty');
    if (_providers.any((item) =>
        item.id != id &&
        item.name.trim().toLowerCase() == newName.trim().toLowerCase())) {
      throw Exception('Provider already exists');
    }
    provider.name = newName;
  }

  void addProvider(BankProvider provider) {
    if (provider.id.trim().isEmpty) {
      throw Exception('Provider ID cannot be empty');
    }
    if (provider.name.trim().isEmpty) {
      throw Exception('Provider name cannot be empty');
    }
    if (_providers.any((item) => item.id == provider.id)) {
      throw Exception('Provider ID already exists');
    }
    if (_providers.any(
      (item) => item.name.trim().toLowerCase() == provider.name.trim().toLowerCase(),
    )) {
      throw Exception('Provider already exists');
    }
    _providers.add(provider);
  }
}
