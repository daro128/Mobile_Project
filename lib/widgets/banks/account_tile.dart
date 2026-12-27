import 'package:flutter/material.dart';

import '../../models/bank_account.dart';
import '../../models/bank_provider.dart';
import '../../utils/format_money.dart';
import '../common/item_tile.dart';
import '../common/panel.dart';
import 'provider_display.dart';

Widget accountIcon(AccountType type) {
  switch (type) {
    case AccountType.savings:
      return const IconBadge(Icon(Icons.savings_outlined));
    case AccountType.checking:
      return const IconBadge(Icon(Icons.credit_card));
    case AccountType.business:
      return const IconBadge(Icon(Icons.business_center_outlined));
    case AccountType.wallet:
      return const IconBadge(Icon(Icons.account_balance_wallet_outlined));
  }
}

class AccountTile extends StatelessWidget {
  final BankAccount account;
  final BankProvider? provider;
  final VoidCallback onTap;

  const AccountTile(
      {super.key, required this.account, this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bank = provider;
    String subtitle = account.type.label;
    if (bank != null) {
      subtitle = '${bank.displayName} • $subtitle';
    }
    return ItemTile(
      accountIcon(account.type),
      account.name,
      subtitle,
      amount: formatMoney(account.balance),
      onTap: onTap,
    );
  }
}
