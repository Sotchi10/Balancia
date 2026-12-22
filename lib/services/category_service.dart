import '../models/category.dart';

class CategoryService {
  final List<Category> _categories = [
    Category(id: 1, name: 'Food', budgetType: BudgetType.needs),
    Category(id: 2, name: 'Rent', budgetType: BudgetType.needs),
    Category(id: 3, name: 'Transportation', budgetType: BudgetType.needs),
    Category(id: 4, name: 'Shopping', budgetType: BudgetType.wants),
    Category(id: 5, name: 'Entertainment', budgetType: BudgetType.wants),
    Category(id: 6, name: 'Healthcare', budgetType: BudgetType.needs),
    Category(id: 7, name: 'Education', budgetType: BudgetType.needs),
  ];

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
