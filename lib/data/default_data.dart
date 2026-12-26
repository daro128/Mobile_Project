import '../models/bank_provider.dart';
import '../models/budget_category.dart';
import '../models/transaction.dart';

// Sample banks for the offline demo.
const aba = BankProvider(
  id: 'aba',
  name: 'ABA',
  description: 'Personal savings',
);

const acleda = BankProvider(
  id: 'acleda',
  name: 'ACLEDA',
  description: 'Everyday checking',
);

const wing = BankProvider(
  id: 'wing',
  name: 'Wing',
  description: 'Daily spending',
);

const canadia = BankProvider(
  id: 'canadia',
  name: 'Canadia',
  description: 'Household expenses',
);

const sathapana = BankProvider(
  id: 'sathapana',
  name: 'Sathapana',
  description: 'Travel savings',
);

const defaultProviders = [aba, acleda, wing, canadia, sathapana];

// Fixed categories shared by the simulator and the budget screens.
const foodCategory =
    BudgetCategory(id: 'food', name: 'Food & Drinks', icon: 'restaurant');
const transportCategory =
    BudgetCategory(id: 'transport', name: 'Transport', icon: 'bus');
const shoppingCategory =
    BudgetCategory(id: 'shopping', name: 'Shopping', icon: 'shopping_bag');
const entertainmentCategory =
    BudgetCategory(id: 'entertainment', name: 'Entertainment', icon: 'movie');
const educationCategory =
    BudgetCategory(id: 'education', name: 'Education', icon: 'school');
const othersCategory =
    BudgetCategory(id: 'others', name: 'Others', icon: 'more');

const salaryCategory = BudgetCategory(
    id: 'salary',
    name: 'Salary',
    icon: 'payments',
    type: TransactionType.income);
const freelanceCategory = BudgetCategory(
    id: 'freelance',
    name: 'Freelance',
    icon: 'work',
    type: TransactionType.income);

const defaultCategories = [
  foodCategory,
  transportCategory,
  shoppingCategory,
  entertainmentCategory,
  educationCategory,
  othersCategory,
  salaryCategory,
  freelanceCategory,
];

const demoFoodLimit = 100.0;
const demoTransportLimit = 50.0;

// Simulator settings and sample descriptions.
const defaultInterval = Duration(seconds: 5);
const demoTransactionCount = 5;

String transactionDescription(String categoryId) {
  switch (categoryId) {
    case 'salary':
      return 'Salary deposit';
    case 'freelance':
      return 'Freelance payment';
    case 'food':
      return 'Lunch at a cafe';
    case 'transport':
      return 'Tuk-tuk ride';
    case 'shopping':
      return 'Clothing purchase';
    case 'entertainment':
      return 'Cinema tickets';
    case 'education':
      return 'Course materials';
    default:
      return 'Other purchase';
  }
}
