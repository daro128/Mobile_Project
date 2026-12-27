import 'package:flutter/material.dart';

import '../../models/bank_provider.dart';
import '../common/panel.dart';

export '../../utils/provider_name.dart';

Widget providerIcon(BankProvider? bank, {double size = 48}) {
  if (bank != null && !bank.isCustom) {
    switch (bank.id) {
      case 'aba':
        return IconBadge(const Text('ABA'), size: size);
      case 'acleda':
        return IconBadge(const Text('ACL'), size: size);
      case 'wing':
        return IconBadge(const Text('WNG'), size: size);
      case 'canadia':
        return IconBadge(const Text('CNB'), size: size);
      case 'sathapana':
        return IconBadge(const Text('STP'), size: size);
    }
  }
  return IconBadge(const Icon(Icons.account_balance_outlined), size: size);
}
