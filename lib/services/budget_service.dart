import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import 'savings_service.dart';
import 'transaction_service.dart';

class BudgetService {
  final TransactionService _transactions;
  final SavingsService? _savings;
  final Map<String, Budget> _budgets = {};

  BudgetService(this._transactions, [this._savings]);

  void setBudget(Budget budget) {
    validateBudget(budget);
    _budgets[_key(budget.month, budget.year)] = budget;
  }

  Budget getBudget(int month, int year) {
    _validatePeriod(month, year);
    final budget = _budgets[_key(month, year)];
    if (budget == null) {
      throw Exception('Budget not found for this month.');
    }
    return budget;
  }

  bool hasBudget(int month, int year) {
    _validatePeriod(month, year);
    return _budgets.containsKey(_key(month, year));
  }

  Budget changeBudgetRule(int month, int year, BudgetRule rule) {
    getBudget(month, year);
    final budget = Budget(month: month, year: year, rule: rule);
    setBudget(budget);
    return budget;
  }

  Budget updateBudget(
    Budget budget, {
    double? spendingPercent,
    double? needsPercent,
    double? wantsPercent,
    double? savingsPercent,
  }) {
    if (!identical(getBudget(budget.month, budget.year), budget)) {
      throw Exception('Budget has changed.');
    }
    final updated = Budget(
      month: budget.month,
      year: budget.year,
      rule: budget.rule,
      spendingPercent: spendingPercent ?? budget.spendingPercent,
      needsPercent: needsPercent ?? budget.needsPercent,
      wantsPercent: wantsPercent ?? budget.wantsPercent,
      savingsPercent: savingsPercent ?? budget.savingsPercent,
      isCustom: budget.isCustom,
    );
    setBudget(updated);
    return updated;
  }

  Map<BudgetType, double> calculateAllocations(int month, int year) {
    return allocate(
      getBudget(month, year),
      _transactions.getTotalIncome(month, year),
    );
  }

  Map<BudgetType, double> allocate(Budget budget, double income) {
    validateBudget(budget);
    final incomeCents = (income * 100).round();
    final allocations = <BudgetType, double>{};
    var runningPercent = 0.0;
    var allocatedCents = 0;
    for (final entry in budget.percentages.entries) {
      runningPercent += entry.value;
      final runningCents = entry.key == BudgetType.savings
          ? incomeCents
          : (incomeCents * (runningPercent / 100)).round();
      allocations[entry.key] = (runningCents - allocatedCents) / 100;
      allocatedCents = runningCents;
    }
    return allocations;
  }

  Map<BudgetType, double> getActualSpending(int month, int year) {
    final budget = getBudget(month, year);
    final spending = <BudgetType, double>{};
    if (budget.rule == BudgetRule.spendingSavings) {
      spending[BudgetType.spending] = 0;
    } else {
      spending[BudgetType.needs] = 0;
      spending[BudgetType.wants] = 0;
    }
    for (final transaction in _transactions.getMonthlyTransactions(
      month,
      year,
    )) {
      if (transaction.type == TransactionType.expense) {
        BudgetType group = BudgetType.spending;
        if (budget.rule == BudgetRule.needsWantsSavings) {
          group = _transactions.categories
              .getCategory(transaction.categoryId!)
              .budgetType;
        }
        spending[group] = _money(spending[group]! + transaction.amount);
      }
    }
    return spending;
  }

  Map<BudgetType, double> getActualGroupAmounts(int month, int year) {
    final actual = getActualSpending(month, year);
    actual[BudgetType.savings] =
        _savings?.getTotalContributions(month, year) ?? 0;
    return actual;
  }

  Map<BudgetType, double> getRemainingBudgets(int month, int year) {
    final allocations = calculateAllocations(month, year);
    final actual = getActualGroupAmounts(month, year);
    final remaining = <BudgetType, double>{};
    for (final group in allocations.keys) {
      remaining[group] = _money(allocations[group]! - actual[group]!);
    }
    return remaining;
  }

  Map<BudgetType, double> getOverspending(int month, int year) {
    final remaining = getRemainingBudgets(month, year);
    final overspending = <BudgetType, double>{};
    for (final group in remaining.keys) {
      final amount = remaining[group]!;
      overspending[group] = amount < 0 ? -amount : 0;
    }
    return overspending;
  }

  void setSpendingLimit(int month, int year, int categoryId, double limit) {
    if (!limit.isFinite || limit < 0) {
      throw Exception('Spending limit must be nonnegative.');
    }
    final cents = limit * 100;
    if ((cents - cents.round()).abs() > 0.000001) {
      throw Exception('Limit must have at most two decimal places.');
    }
    final category = _transactions.categories.getCategory(categoryId);
    final budget = getBudget(month, year);
    BudgetType group = BudgetType.spending;
    if (budget.rule == BudgetRule.needsWantsSavings) {
      group = category.budgetType;
    }
    double total = 0;
    for (final item in _transactions.categories.getCategories()) {
      if (budget.rule == BudgetRule.spendingSavings ||
          item.budgetType == group) {
        total += item.id == categoryId ? limit : item.spendingLimit;
      }
    }
    if (total > calculateAllocations(month, year)[group]!) {
      throw Exception('Category limits exceed the budget allocation.');
    }
    category.spendingLimit = limit;
  }

  void validateBudget(Budget budget) {
    _validatePeriod(budget.month, budget.year);
    final percentages = [
      budget.spendingPercent,
      budget.needsPercent,
      budget.wantsPercent,
      budget.savingsPercent,
    ];
    for (final percent in percentages) {
      if (!percent.isFinite || percent < 0 || percent > 100) {
        throw Exception('Percentages must be between 0 and 100.');
      }
    }
    double total = budget.spendingPercent + budget.savingsPercent;
    if (budget.rule == BudgetRule.needsWantsSavings) {
      total = budget.needsPercent + budget.wantsPercent + budget.savingsPercent;
    }
    if ((total - 100).abs() > 0.000001) {
      throw Exception('Percentages must total 100.');
    }
  }

  void _validatePeriod(int month, int year) {
    if (month < 1 || month > 12 || year < 1) {
      throw Exception('Invalid month or year.');
    }
  }

  String _key(int month, int year) {
    return '$year-$month';
  }

  double _money(double amount) {
    return (amount * 100).round() / 100;
  }
}
