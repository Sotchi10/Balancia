import 'package:balancia/models/budget.dart';
import 'package:balancia/models/category.dart';
import 'package:balancia/models/transaction.dart';
import 'package:balancia/services/budget_service.dart';
import 'package:balancia/services/savings_service.dart';
import 'package:balancia/services/transaction_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BudgetService', () {
    late TransactionService transactions;
    late BudgetService budgets;

    setUp(() {
      transactions = TransactionService();
      budgets = BudgetService(transactions, SavingsService());
      transactions.addTransaction(
        Transaction(
          id: 1,
          description: 'Salary',
          amount: 1000,
          type: TransactionType.income,
          date: DateTime(2026, 1, 1),
        ),
      );
    });

    test('calculates default 50/30/20 from recorded income', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      expect(budgets.calculateAllocations(1, 2026), {
        BudgetType.needs: 500,
        BudgetType.wants: 300,
        BudgetType.savings: 200,
      });
    });

    test('calculates default 75/25 with a Spending group', () {
      budgets.setBudget(
        Budget(
          month: 1,
          year: 2026,
          rule: BudgetRule.spendingSavings,
          savingsPercent: 25,
        ),
      );
      expect(budgets.calculateAllocations(1, 2026), {
        BudgetType.spending: 750,
        BudgetType.savings: 250,
      });
    });

    test('allocates a single cent once across three groups', () {
      final budget = Budget(
        month: 1,
        year: 2026,
        wantsPercent: 50,
        savingsPercent: 0,
      );
      expect(budgets.allocate(budget, 0.01), {
        BudgetType.needs: 0.01,
        BudgetType.wants: 0,
        BudgetType.savings: 0,
      });
    });

    test('customizes three groups and two groups', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      budgets.updateBudget(
        budgets.getBudget(1, 2026),
        needsPercent: 60,
        wantsPercent: 25,
        savingsPercent: 15,
      );
      expect(budgets.calculateAllocations(1, 2026), {
        BudgetType.needs: 600,
        BudgetType.wants: 250,
        BudgetType.savings: 150,
      });
      budgets.changeBudgetRule(1, 2026, BudgetRule.spendingSavings);
      budgets.updateBudget(
        budgets.getBudget(1, 2026),
        spendingPercent: 80,
        savingsPercent: 20,
      );
      expect(budgets.calculateAllocations(1, 2026), {
        BudgetType.spending: 800,
        BudgetType.savings: 200,
      });
    });

    test('rejects invalid totals, negatives, and values above 100', () {
      expect(() {
        budgets.setBudget(Budget(month: 1, year: 2026, needsPercent: 40));
      }, throwsException);
      expect(() {
        budgets.setBudget(Budget(month: 1, year: 2026, needsPercent: -10));
      }, throwsException);
      expect(() {
        budgets.setBudget(Budget(month: 1, year: 2026, needsPercent: 110));
      }, throwsException);
      expect(() {
        budgets.setBudget(
          Budget(
            month: 1,
            year: 2026,
            rule: BudgetRule.spendingSavings,
            spendingPercent: 80,
            savingsPercent: 25,
          ),
        );
      }, throwsException);
    });

    test('uses all recorded income once and recalculates after edits', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      transactions.addUnexpectedIncome(
        id: 2,
        description: 'Gift',
        amount: 100,
        date: DateTime(2026, 1, 5),
      );
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.needs], 550);
      transactions.editTransaction(
        Transaction(
          id: 2,
          description: 'Gift',
          amount: 200,
          type: TransactionType.income,
          date: DateTime(2026, 1, 5),
          incomeSource: IncomeSource.unexpected,
        ),
      );
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.needs], 600);
      transactions.deleteTransaction(2);
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.needs], 500);
    });

    test('returns zero allocations with zero recorded income', () {
      budgets.setBudget(Budget(month: 2, year: 2026));
      expect(budgets.calculateAllocations(2, 2026)[BudgetType.needs], 0);
    });

    test('keeps each month’s rule and transactions separate', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      budgets.setBudget(Budget(month: 2, year: 2026));
      transactions.addTransaction(
        Transaction(
          id: 2,
          description: 'February income',
          amount: 500,
          type: TransactionType.income,
          date: DateTime(2026, 2, 1),
        ),
      );
      budgets.changeBudgetRule(2, 2026, BudgetRule.spendingSavings);
      expect(budgets.getBudget(1, 2026).rule, BudgetRule.needsWantsSavings);
      expect(budgets.calculateAllocations(1, 2026)[BudgetType.needs], 500);
      expect(budgets.calculateAllocations(2, 2026)[BudgetType.spending], 375);
      expect(transactions.getTransactions(), hasLength(2));
    });

    test('identifies overspending without rejecting the expense', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      transactions.addTransaction(
        Transaction(
          id: 2,
          description: 'Rent',
          amount: 600,
          type: TransactionType.expense,
          categoryId: 2,
          date: DateTime(2026, 1, 2),
        ),
      );
      expect(budgets.getActualSpending(1, 2026)[BudgetType.needs], 600);
      expect(budgets.getRemainingBudgets(1, 2026)[BudgetType.needs], -100);
      expect(budgets.getOverspending(1, 2026)[BudgetType.needs], 100);
    });

    test('keeps category limits within the selected allocation', () {
      budgets.setBudget(Budget(month: 1, year: 2026));
      budgets.setSpendingLimit(1, 2026, 2, 400);
      expect(transactions.categories.getCategory(2).spendingLimit, 400);
      expect(() {
        budgets.setSpendingLimit(1, 2026, 1, 200);
      }, throwsException);
    });
  });
}
