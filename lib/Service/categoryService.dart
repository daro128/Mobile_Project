
import '../models/category.dart';

class CategoryService {
  final List<Category> _categories = [];

  List<Category> get categories => List.unmodifiable(_categories);

  Category? getCategoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  // Get categories by type
  List<Category> getCategoriesByType(CategoryType type) {
    return _categories.where((category) => category.type == type).toList();
  }

  void addCategory(Category category) {
    if (category.id.trim().isEmpty) {
      throw Exception('Category ID cannot be empty');
    }

    if (category.name.trim().isEmpty) {
      throw Exception('Category name cannot be empty');
    }

    if (_categories.any((item) => item.id == category.id)) {
      throw Exception('Category ID already exists');
    }

    if (_categories.any((item) =>
        item.type == category.type &&
        item.name.trim().toLowerCase() ==
            category.name.trim().toLowerCase())) {
      throw Exception('Category already exists');
    }

    _categories.add(category);
  }

  void updateCategory(Category updatedCategory) {
    final index =
        _categories.indexWhere((c) => c.id == updatedCategory.id);

    if (index == -1) {
      throw Exception('Category not found');
    }

    if (updatedCategory.name.trim().isEmpty) {
      throw Exception('Category name cannot be empty');
    }

    if (_categories.any((c) =>
        c.id != updatedCategory.id &&
        c.type == updatedCategory.type &&
        c.name.trim().toLowerCase() ==
            updatedCategory.name.trim().toLowerCase())) {
      throw Exception('Category already exists');
    }

    _categories[index].name = updatedCategory.name;
    _categories[index].type = updatedCategory.type;
  }

  void deleteCategory(String id) {
    final index = _categories.indexWhere((c) => c.id == id);

    if (index == -1) {
      throw Exception('Category not found');
    }

    _categories.removeAt(index);
  }
}
