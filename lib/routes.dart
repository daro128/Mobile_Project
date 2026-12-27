import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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

  // Rebuild open detail pages when the simulator or a form changes the data.
  Widget livePage(WidgetBuilder buildPage) {
    return ListenableBuilder(
      listenable: accounts,
      builder: (context, child) {
        return buildPage(context);
      },
    );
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
          return MainTabs(accounts: accounts, tab: tab);
        },
        routes: [
          GoRoute(
            path: 'banks/add',
            builder: (context, state) {
              return AddProviderScreen(accounts);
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
              return livePage(
                  (context) => ProviderDetailsScreen(accounts, bank));
            },
            routes: [
              GoRoute(
                path: 'add-account',
                builder: (context, state) {
                  final id = state.pathParameters['bankId']!;
                  if (accounts.getProviderById(id) == null) {
                    return const MissingPage();
                  }
                  return AddAccountScreen(accounts, id);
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
                  return livePage(
                      (context) => AccountDetailsScreen(accounts, id));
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
              return livePage((context) => BudgetFormScreen(budgets));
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
              return livePage(
                  (context) => BudgetFormScreen(budgets, category: category));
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
