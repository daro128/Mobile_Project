import '../models/bank_provider.dart';

extension ProviderDisplay on BankProvider {
  String get displayName {
    if (isCustom) {
      return name;
    }
    return '$name Bank';
  }
}
