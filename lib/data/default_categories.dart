import '../models/category.dart';

List<Category> createDefaultCategories() => [
  Category(id: 1, name: 'Food', budgetType: BudgetType.needs),
  Category(id: 2, name: 'Rent', budgetType: BudgetType.needs),
  Category(id: 3, name: 'Transportation', budgetType: BudgetType.needs),
  Category(id: 4, name: 'Shopping', budgetType: BudgetType.wants),
  Category(id: 5, name: 'Entertainment', budgetType: BudgetType.wants),
  Category(id: 6, name: 'Healthcare', budgetType: BudgetType.needs),
  Category(id: 7, name: 'Education', budgetType: BudgetType.needs),
];
