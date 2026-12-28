import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bank_account.dart';
import '../../services/bank_service.dart';
import '../../utils/format_money.dart';

class AddAccountScreen extends StatefulWidget {
  final BankService accounts;
  final String providerId;
  final ValueChanged<String> onSaved;

  const AddAccountScreen(
    this.accounts,
    this.providerId, {
    super.key,
    required this.onSaved,
  });

  @override
  State<AddAccountScreen> createState() {
    return _AddAccountScreenState();
  }
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final formKey = GlobalKey<FormState>();

  late String providerId = widget.providerId;
  AccountType type = AccountType.savings;

  String name = '';
  double initialBalance = 0;

  void saveAccount() {
    if (!formKey.currentState!.validate()) {
      return;
    }
    formKey.currentState!.save();

    widget.accounts.addBankAccount(
      BankAccount(
        id: 'account-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        type: type,
        providerId: providerId,
        balance: initialBalance,
      ),
    );

    widget.onSaved(providerId);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final banks = widget.accounts.getBankProviders();

    final content = Form(
      key: formKey,
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: providerId,
            isExpanded: true,
            decoration: const InputDecoration(
              errorMaxLines: 3,
              labelText: 'Bank Provider',
            ),
            items: [
              for (final bank in banks)
                DropdownMenuItem(
                  value: bank.id,
                  child: Text(bank.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                providerId = value;
              }
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            decoration: const InputDecoration(
              errorMaxLines: 3,
              labelText: 'Account Name',
              hintText: 'e.g., My Savings',
            ),
            onSaved: (value) {
              name = value!.trim();
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter account name.';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<AccountType>(
            initialValue: type,
            isExpanded: true,
            decoration: const InputDecoration(
              errorMaxLines: 3,
              labelText: 'Account Type',
            ),
            items: [
              for (final option in AccountType.values)
                DropdownMenuItem(
                  value: option,
                  child: Text(option.label),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                type = value;
              }
            },
          ),
          const SizedBox(height: 18),
          TextFormField(
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              errorMaxLines: 3,
              labelText: 'Initial Balance (USD)',
              hintText: '0.00',
              prefixText: r'$ ',
            ),
            onSaved: (value) {
              initialBalance = parseMoney(value ?? '') ?? 0;
            },
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return null;
              }

              final amount = parseMoney(value);

              if (amount == null || amount < 0) {
                return 'Enter a valid balance.';
              }

              return null;
            },
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Add Account'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 640,
            height: double.infinity,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: content,
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Center(
          heightFactor: 1,
          child: Container(
            width: 640,
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.black, foregroundColor: Colors.white),
              onPressed: saveAccount,
              child: const Text('Save Account'),
            ),
          ),
        ),
      ),
    );
  }
}
