import '../data/default_categories.dart';
import '../models/category.dart';

class CategoryService {
  final List<Category> _categories = createDefaultCategories();

  Category createCategory({
    required String name,
    required BudgetType budgetType,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Enter a category name.');
    }
    final normalizedName = trimmedName.toLowerCase();
    if (_categories.any(
      (category) => category.name.trim().toLowerCase() == normalizedName,
    )) {
      throw ArgumentError('A category with that name already exists.');
    }

    final ids = _categories.map((category) => category.id).toSet();
    var id = _categories.length + 1;
    while (ids.contains(id)) {
      id++;
    }
    final category = Category(
      id: id,
      name: trimmedName,
      budgetType: budgetType,
    );
    addCategory(category);
    return category;
  }

  void addCategory(Category category) {
    if (category.id <= 0 ||
        category.name.trim().isEmpty ||
        category.budgetType == BudgetType.spending ||
        category.budgetType == BudgetType.savings ||
        !category.spendingLimit.isFinite ||
        category.spendingLimit < 0) {
      throw Exception('Invalid spending category.');
    }
    for (final item in _categories) {
      if (item.id == category.id) {
        throw Exception('Category ID already exists.');
      }
    }
    _categories.add(category);
  }

  Category getCategory(int id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    throw Exception('Category not found.');
  }

  List<Category> getCategories() {
    return List<Category>.from(_categories);
  }
}
