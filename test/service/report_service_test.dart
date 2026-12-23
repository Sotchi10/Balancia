import 'package:balancia/models/budget.dart';
import 'package:balancia/models/category.dart';
import 'package:balancia/models/savings_contribution.dart';
import 'package:balancia/models/savings_goal.dart';
import 'package:balancia/models/transaction.dart';
import 'package:balancia/services/budget_service.dart';
import 'package:balancia/services/report_service.dart';
import 'package:balancia/services/savings_service.dart';
import 'package:balancia/services/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportService workflows', () {
    late TransactionService transactions;
    late SavingsService savings;
    late BudgetService budgets;
    late ReportService reports;

    setUp(() {
      transactions = TransactionService();
      savings = SavingsService();
      budgets = BudgetService(transactions, savings);
      reports = ReportService(transactions, budgets, savings);
      transactions.addTransaction(
        Transaction(
          id: 1,
          description: 'Salary',
          amount: 1000,
          type: TransactionType.income,
          date: DateTime(2026, 1, 1),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 2,
          description: 'Groceries',
          amount: 100,
          type: TransactionType.expense,
          categoryId: 1,
          date: DateTime(2026, 1, 2),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 3,
          description: 'Entertainment',
          amount: 50,
          type: TransactionType.expense,
          categoryId: 5,
          date: DateTime(2026, 1, 3),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 4,
          description: 'Transportation',
          amount: 30,
          type: TransactionType.expense,
          categoryId: 3,
          date: DateTime(2026, 1, 4),
        ),
      );
      savings.addGoal(SavingsGoal(id: 1, name: 'Emergency', targetAmount: 500));
      savings.addContribution(
        SavingsContribution(
          id: 1,
          goalId: 1,
          amount: 100,
          date: DateTime(2026, 1, 5),
        ),
      );
    });

    test('scenario 1: 75/25 keeps planned and actual savings separate', () {
      budgets.setBudget(
        Budget(
          month: 1,
          year: 2026,
          rule: BudgetRule.spendingSavings,
          savingsPercent: 25,
        ),
      );
      expect(reports.getTotalIncome(1, 2026), 1000);
      expect(reports.getTotalExpenses(1, 2026), 180);
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.spending], 750);
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.savings], 250);
      expect(budgets.getRemainingBudgets(1, 2026)[BudgetType.spending], 570);
      expect(reports.getTotalSavings(1, 2026), 100);
      expect(reports.getAvailableBalance(1, 2026), 570);
      expect(reports.getTotalFinancialBalance(1, 2026), 820);
      expect(
        reports.getBudgetVersusActual(1, 2026)[BudgetType.savings]!['actual'],
        100,
      );
    });

    test('scenario 2: 50/30/20 classifies Needs and Wants', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      expect(budgets.getRemainingBudgets(1, 2026)[BudgetType.needs], 370);
      expect(budgets.getRemainingBudgets(1, 2026)[BudgetType.wants], 250);
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.savings], 200);
      expect(reports.getSpendingByGroup(1, 2026)[BudgetType.needs], 130);
      expect(reports.getSpendingByGroup(1, 2026)[BudgetType.wants], 50);
      expect(reports.getExpensesByCategory(1, 2026), {1: 100, 5: 50, 3: 30});
      expect(reports.getAvailableBalance(1, 2026), 620);
      expect(reports.getMonthlySummary(1, 2026)['actualSavings'], 100);
      expect(reports.getMonthlySummary(1, 2026)['plannedSavings'], 200);
    });

    test('edits and deletions change reports without double counting', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      transactions.editTransaction(
        Transaction(
          id: 2,
          description: 'Shopping',
          amount: 150,
          type: TransactionType.expense,
          categoryId: 4,
          date: DateTime(2026, 1, 2),
        ),
      );
      expect(reports.getTotalExpenses(1, 2026), 230);
      expect(reports.getExpensesByCategory(1, 2026).containsKey(1), false);
      expect(reports.getExpensesByCategory(1, 2026)[4], 150);
      expect(reports.getSpendingByGroup(1, 2026)[BudgetType.wants], 200);
      transactions.deleteTransaction(2);
      expect(reports.getTotalExpenses(1, 2026), 80);
      expect(reports.getAvailableBalance(1, 2026), 720);
      expect(reports.getTotalSavings(1, 2026), 100);
    });

    test('separates another month and year and reports an empty month', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      budgets.setBudget(Budget(month: 2, year: 2026));
      transactions.addTransaction(
        Transaction(
          id: 5,
          description: 'February salary',
          amount: 500,
          type: TransactionType.income,
          date: DateTime(2026, 2, 1),
        ),
      );
      transactions.addTransaction(
        Transaction(
          id: 6,
          description: 'Next year salary',
          amount: 300,
          type: TransactionType.income,
          date: DateTime(2027, 1, 1),
        ),
      );
      expect(reports.getTotalIncome(1, 2026), 1000);
      expect(reports.getTotalIncome(2, 2026), 500);
      expect(reports.getTotalIncome(1, 2027), 300);
      expect(reports.getAvailableBalance(1, 2027), 300);
      expect(reports.getTotalIncome(3, 2026), 0);
      expect(reports.getTotalExpenses(3, 2026), 0);
      expect(reports.getTotalSavings(3, 2026), 0);
      expect(reports.getExpensesByCategory(3, 2026), isEmpty);
      final empty = reports.getMonthlySummary(3, 2026);
      expect(empty['income'], 0);
      expect(empty['budgetVersusActual'], isEmpty);
    });
  });
}
