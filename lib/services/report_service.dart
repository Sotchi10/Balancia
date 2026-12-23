import '../models/category.dart';
import '../models/transaction.dart';
import 'budget_service.dart';
import 'savings_service.dart';
import 'transaction_service.dart';

class ReportService {
  final TransactionService _transactions;
  final BudgetService _budgets;
  final SavingsService? _savings;

  ReportService(this._transactions, this._budgets, [this._savings]);

  double getTotalIncome(int month, int year) {
    return _transactions.getTotalIncome(month, year);
  }

  double getTotalExpenses(int month, int year) {
    return _transactions.getTotalExpenses(month, year);
  }

  double getTotalSavings(int month, int year) {
    return _savings?.getTotalContributions(month, year) ?? 0;
  }

  double getPlannedSavings(int month, int year) {
    if (!_budgets.hasBudget(month, year)) return 0;
    return _budgets.calculateAllocations(month, year)[BudgetType.savings]!;
  }

  double getTotalFinancialBalance(int month, int year) {
    return _money(getTotalIncome(month, year) - getTotalExpenses(month, year));
  }

  double getRemainingBalance(int month, int year) {
    return getTotalFinancialBalance(month, year);
  }

  double getAvailableBalance(int month, int year) {
    return _money(
      getTotalFinancialBalance(month, year) - getPlannedSavings(month, year),
    );
  }

  Map<int, double> getExpensesByCategory(int month, int year) {
    final totals = <int, double>{};
    for (final transaction in _transactions.getMonthlyTransactions(
      month,
      year,
    )) {
      if (transaction.type == TransactionType.expense) {
        final id = transaction.categoryId!;
        totals[id] = _money((totals[id] ?? 0) + transaction.amount);
      }
    }
    return totals;
  }

  Map<BudgetType, double> getSpendingByGroup(int month, int year) {
    return _budgets.getActualSpending(month, year);
  }

  Map<BudgetType, Map<String, double>> getBudgetVersusActual(
    int month,
    int year,
  ) {
    final allocations = _budgets.calculateAllocations(month, year);
    final actual = _budgets.getActualGroupAmounts(month, year);
    final remaining = _budgets.getRemainingBudgets(month, year);
    final comparison = <BudgetType, Map<String, double>>{};
    for (final group in allocations.keys) {
      comparison[group] = {
        'allocated': allocations[group]!,
        'actual': actual[group]!,
        'remaining': remaining[group]!,
      };
    }
    return comparison;
  }

  Map<String, Object> getMonthlySummary(int month, int year) {
    final summary = <String, Object>{
      'income': getTotalIncome(month, year),
      'expenses': getTotalExpenses(month, year),
      'actualSavings': getTotalSavings(month, year),
      'plannedSavings': getPlannedSavings(month, year),
      'availableBalance': getAvailableBalance(month, year),
      'totalFinancialBalance': getTotalFinancialBalance(month, year),
      'expensesByCategory': getExpensesByCategory(month, year),
    };
    if (_budgets.hasBudget(month, year)) {
      summary['spendingByGroup'] = getSpendingByGroup(month, year);
      summary['budgetVersusActual'] = getBudgetVersusActual(month, year);
      summary['overspending'] = _budgets.getOverspending(month, year);
    } else {
      summary['spendingByGroup'] = <BudgetType, double>{};
      summary['budgetVersusActual'] = <BudgetType, Map<String, double>>{};
      summary['overspending'] = <BudgetType, double>{};
    }
    return summary;
  }

  double _money(double amount) {
    return (amount * 100).round() / 100;
  }
}
