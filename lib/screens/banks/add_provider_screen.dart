import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/bank_provider.dart';
import '../../services/bank_service.dart';
import '../../utils/snackbar.dart';
import '../../widgets/banks/provider_display.dart';

class AddProviderScreen extends StatefulWidget {
  final BankService accounts;
  final VoidCallback onSaved;
  const AddProviderScreen(this.accounts, {super.key, required this.onSaved});

  @override
  State<AddProviderScreen> createState() {
    return _AddProviderScreenState();
  }
}

class _AddProviderScreenState extends State<AddProviderScreen> {
  final formKey = GlobalKey<FormState>();
  late final List<BankProvider> providers;
  BankProvider? selectedProvider;
  String customName = '';

  @override
  void initState() {
    super.initState();
    providers = widget.accounts.getAvailableProviders();
    if (providers.isNotEmpty) {
      selectedProvider = providers.first;
    }
  }

  void saveProvider() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final provider = widget.accounts.createBankProvider(
      selected: selectedProvider,
      customName: customName,
    );
    widget.onSaved();
    context.pop(provider);
    showSuccess(context, 'Bank provider added successfully.');
  }

  Widget providerTile(BankProvider? provider) {
    final selected = provider == selectedProvider;
    return ListTile(
      leading: providerIcon(provider, size: 36),
      title: Text(provider?.displayName ?? 'Other Bank'),
      selected: selected,
      selectedColor: Colors.black,
      selectedTileColor: Colors.grey.shade200,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () {
        if (selected) {
          return;
        }
        setState(() {
          selectedProvider = provider;
        });
        if (provider != null) {
          formKey.currentState!.validate();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Select a Provider'),
        const SizedBox(height: 12),
        Card(
          color: Colors.white,
          child: Column(
            children: [
              for (final provider in providers) providerTile(provider),
              providerTile(null),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Form(
          key: formKey,
          child: TextFormField(
            decoration: const InputDecoration(
              errorMaxLines: 3,
              labelText: 'Custom Provider Name',
              hintText: 'Enter custom bank name',
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: (value) {
              customName = value;
              if (value.isNotEmpty && selectedProvider != null) {
                setState(() {
                  selectedProvider = null;
                });
              }
            },
            validator: (value) {
              return widget.accounts.validateProvider(
                selected: selectedProvider,
                customName: value ?? '',
              );
            },
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Add Provider'),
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
              onPressed: saveProvider,
              child: const Text('Save Provider'),
            ),
          ),
        ),
      ),
    );
  }
}
