import 'package:balancia/models/budget.dart';
import 'package:balancia/models/category.dart';
import 'package:balancia/models/transaction.dart';
import 'package:balancia/services/budget_service.dart';
import 'package:balancia/services/category_service.dart';
import 'package:balancia/services/report_service.dart';
import 'package:balancia/services/savings_service.dart';
import 'package:balancia/services/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Categories', () {
    test('contains common spending categories and rejects invalid IDs', () {
      final categories = CategoryService();
      expect(categories.getCategory(1).name, 'Food');
      expect(categories.getCategory(7).name, 'Education');
      expect(() {
        categories.getCategory(99);
      }, throwsException);
      expect(() {
        categories.addCategory(
          Category(id: 8, name: 'Bad', budgetType: BudgetType.savings),
        );
      }, throwsException);
    });

    test('adds a custom spending category', () {
      final categories = CategoryService();
      categories.addCategory(
        Category(id: 8, name: 'Utilities', budgetType: BudgetType.needs),
      );
      expect(categories.getCategory(8).name, 'Utilities');
      expect(() {
        categories.addCategory(
          Category(id: 8, name: 'Duplicate', budgetType: BudgetType.needs),
        );
      }, throwsException);
    });

    test('sums one category and classifies it under either rule', () {
      final transactions = TransactionService();
      final savings = SavingsService();
      final budgets = BudgetService(transactions, savings);
      final reports = ReportService(transactions, budgets, savings);
      transactions.addTransaction(
        Transaction(
          id: 1,
          description: 'Income',
          amount: 1000,
          type: TransactionType.income,
          date: DateTime(2026, 1, 1),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 2,
          description: 'Food',
          amount: 100,
          type: TransactionType.expense,
          categoryId: 1,
          date: DateTime(2026, 1, 2),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 3,
          description: 'More food',
          amount: 20,
          type: TransactionType.expense,
          categoryId: 1,
          date: DateTime(2026, 1, 3),
        ),
      );
      budgets.setBudget(Budget(month: 1, year: 2026));
      expect(reports.getExpensesByCategory(1, 2026)[1], 120);
      expect(reports.getSpendingByGroup(1, 2026)[BudgetType.needs], 120);
      budgets.changeBudgetRule(1, 2026, BudgetRule.spendingSavings);
      expect(reports.getSpendingByGroup(1, 2026)[BudgetType.spending], 120);
    });
  });
}
