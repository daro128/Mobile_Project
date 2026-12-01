import 'package:test/test.dart';
import '../lib/models/category.dart';
import '../lib/service/categoryService.dart';

void main() {
  group('CategoryService', () {
    test('adds a category', () {
      final service = CategoryService();
      service.addCategory(
          Category(id: 'C1', name: 'Food', type: CategoryType.expense));
      expect(service.categories.length, 1);
      expect(service.getCategoryById('C1')!.name, 'Food');
    });

    test('rejects empty category name', () {
      final service = CategoryService();
      expect(
          () => service.addCategory(
              Category(id: 'C1', name: ' ', type: CategoryType.expense)),
          throwsException);
    });

    test('rejects duplicate category name of same type', () {
      final service = CategoryService();
      service.addCategory(
          Category(id: 'C1', name: 'Food', type: CategoryType.expense));
      expect(
          () => service.addCategory(
              Category(id: 'C2', name: 'food', type: CategoryType.expense)),
          throwsException);
    });

    test('allows same name for different category types', () {
      final service = CategoryService();
      service.addCategory(
          Category(id: 'C1', name: 'Other', type: CategoryType.expense));
      service.addCategory(
          Category(id: 'C2', name: 'Other', type: CategoryType.income));
      expect(service.categories.length, 2);
    });

    test('updates and deletes a category', () {
      final service = CategoryService();
      service.addCategory(
          Category(id: 'C1', name: 'Food', type: CategoryType.expense));
      service.updateCategory(
          Category(id: 'C1', name: 'Meals', type: CategoryType.expense));
      expect(service.getCategoryById('C1')!.name, 'Meals');
      service.deleteCategory('C1');
      expect(service.categories, isEmpty);
    });
  });
}
