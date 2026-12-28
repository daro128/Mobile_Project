import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'models/transaction.dart';
import 'screens/banks/add_account_screen.dart';
import 'screens/banks/add_provider_screen.dart';
import 'screens/banks/bank_details_screen.dart';
import 'screens/budgets/budget_form_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/main_tabs.dart';
import 'screens/transactions/transaction_details_screen.dart';
import 'services/bank_service.dart';

GoRouter createRouter(BankService accounts) {
  final budgets = accounts.budgets;

  // Pushed pages are separate from the tabs. Each key belongs to this router
  // and has a currentState only while its screen is mounted.
  final tabsKey = GlobalKey<MainTabsState>();
  final providerKey = GlobalKey<ProviderDetailsScreenState>();
  final accountKey = GlobalKey<AccountDetailsScreenState>();
  final budgetKey = GlobalKey<BudgetFormScreenState>();

  void refreshTabs() {
    tabsKey.currentState?.refresh();
  }

  void accountAdded(String providerId) {
    refreshTabs();
    providerKey.currentState?.refreshProvider(providerId);
  }

  void refreshOpenPages(Transaction transaction) {
    final account = accounts.getAccountById(transaction.accountId);
    if (account != null) {
      providerKey.currentState?.refreshProvider(account.providerId);
      accountKey.currentState?.refreshAccount(account.id);
    }
    if (transaction.type == TransactionType.expense) {
      budgetKey.currentState?.refreshSpending(transaction.categoryId);
    }
  }

  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) =>
            state.uri.replace(path: '/home').toString(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          final tab = state.uri.queryParameters['tab'] ??
              state.uri.pathSegments.elementAtOrNull(1) ??
              'home';
          return MainTabs(
            key: tabsKey,
            accounts: accounts,
            tab: tab,
            onTransaction: refreshOpenPages,
          );
        },
        routes: [
          GoRoute(
            path: 'banks/add',
            builder: (context, state) {
              return AddProviderScreen(accounts, onSaved: refreshTabs);
            },
          ),
          GoRoute(
            path: 'banks/:bankId',
            builder: (context, state) {
              final bank =
                  accounts.getProviderById(state.pathParameters['bankId']!);
              if (bank == null) {
                return const MissingPage();
              }
              return ProviderDetailsScreen(accounts, bank, key: providerKey);
            },
            routes: [
              GoRoute(
                path: 'add-account',
                builder: (context, state) {
                  final id = state.pathParameters['bankId']!;
                  if (accounts.getProviderById(id) == null) {
                    return const MissingPage();
                  }
                  return AddAccountScreen(accounts, id, onSaved: accountAdded);
                },
              ),
              GoRoute(
                path: 'accounts/:accountId',
                builder: (context, state) {
                  final id = state.pathParameters['accountId']!;
                  final account = accounts.getAccountById(id);
                  if (account == null ||
                      account.providerId != state.pathParameters['bankId']) {
                    return const MissingPage();
                  }
                  return AccountDetailsScreen(accounts, id, key: accountKey);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'transactions/:transactionId',
            builder: (context, state) {
              final id = state.pathParameters['transactionId']!;
              final transaction = accounts.getTransactionById(id);
              if (transaction == null) {
                return const MissingPage();
              }
              return TransactionDetailsScreen(accounts, transaction);
            },
          ),
          GoRoute(
            path: 'budgets/create',
            builder: (context, state) {
              return BudgetFormScreen(budgets,
                  key: budgetKey, onSaved: refreshTabs);
            },
          ),
          GoRoute(
            path: 'budgets/categories',
            builder: (context, state) => CategoriesScreen(budgets),
          ),
          GoRoute(
            path: 'budgets/:categoryId/edit',
            builder: (context, state) {
              final category =
                  budgets.getCategoryById(state.pathParameters['categoryId']!);
              if (category == null || category.monthlyLimit == null) {
                return const MissingPage();
              }
              return BudgetFormScreen(
                budgets,
                key: budgetKey,
                category: category,
                onSaved: refreshTabs,
              );
            },
          ),
        ],
      ),
    ],
  );
}

class MissingPage extends StatelessWidget {
  const MissingPage({super.key});

  @override
  Widget build(BuildContext context) {
    const content =
        Text('This item is not available in the current simulation.');

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: BackButton(onPressed: () => context.pop()),
        title: const Text('Item unavailable'),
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
    );
  }
}
